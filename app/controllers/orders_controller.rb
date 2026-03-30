class OrdersController < ApplicationController
  before_action :authenticate_user!

  def index
    @orders = current_user.orders.includes(:order_items, :products).recent
    @cart_items = current_user.cart_items.includes(:product)
  end

  def show
    @order = current_user.orders.find(params[:id])
  end

  def create
    cart_items = current_user.cart_items.includes(:product)

    if cart_items.empty?
      redirect_to root_path, alert: "Votre panier est vide !"
      return
    end

    # Déterminer la durée depuis le premier cart_item (tous ont la même durée par conception)
    duration = cart_items.first.duration

    # Calculer les totaux
    subtotal      = cart_items.sum { |ci| ci.subtotal }
    deposit_total = cart_items.sum { |ci| ci.deposit_total }
    total         = subtotal + deposit_total

    @order = current_user.orders.build(
      status:        "pending",
      duration:      duration,
      subtotal:      subtotal,
      deposit_total: deposit_total,
      total:         total
    )

    ActiveRecord::Base.transaction do
      @order.save!

      cart_items.each do |ci|
        @order.order_items.create!(
          product:    ci.product,
          quantity:   ci.quantity,
          unit_price: ci.unit_price,
          deposit:    ci.product.deposit,
          duration:   ci.duration
        )
      end
    end

    # Créer la session Stripe
    session = create_stripe_session(@order)
    @order.update!(stripe_session_id: session.id)

    redirect_to session.url, allow_other_host: true
  rescue ActiveRecord::RecordInvalid => e
    redirect_to root_path, alert: "Erreur : #{e.message}"
  end

  def success
    session_id = params[:session_id]
    @order = current_user.orders.find_by(stripe_session_id: session_id)

    if @order
      # Vider le panier
      current_user.cart_items.destroy_all
      @order.update!(stripe_payment_status: "paid", status: "confirmed")
    else
      redirect_to root_path, alert: "Commande introuvable."
    end
  end

  def cancel
    session_id = params[:session_id]
    @order = current_user.orders.find_by(stripe_session_id: session_id)
    @order&.update!(status: "cancelled")
    redirect_to root_path, alert: "Paiement annulé. Votre panier a été conservé."
  end

  private

  def create_stripe_session(order)
    line_items = order.order_items.includes(:product).map do |item|
      {
        price_data: {
          currency:     "eur",
          product_data: {
            name: "#{item.product.name} (#{item.duration_label})",
            description: item.product.description
          },
          unit_amount: item.unit_price * 100  # Stripe attend les centimes
        },
        quantity: item.quantity
      }
    end

    # Ajouter la caution comme ligne séparée
    if order.deposit_total > 0
      line_items << {
        price_data: {
          currency:     "eur",
          product_data: {
            name: "Caution (remboursée au retour)"
          },
          unit_amount: order.deposit_total * 100
        },
        quantity: 1
      }
    end

    Stripe::Checkout::Session.create({
      payment_method_types: ["card"],
      line_items:           line_items,
      mode:                 "payment",
      success_url:          "#{request.base_url}/orders/success?session_id={CHECKOUT_SESSION_ID}",
      cancel_url:           "#{request.base_url}/orders/cancel?session_id={CHECKOUT_SESSION_ID}",
      customer_email:       current_user.email,
      metadata:             { order_id: order.id, user_id: current_user.id }
    })
  end
end
