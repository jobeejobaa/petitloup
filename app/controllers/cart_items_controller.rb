class CartItemsController < ApplicationController
  before_action :authenticate_user!

  def create
    product = Product.find(params[:product_id])
    duration = params[:duration] || "day"

    cart_item = current_user.cart_items.find_or_initialize_by(
      product: product,
      duration: duration
    )

    if cart_item.persisted?
      cart_item.increment!(:quantity)
    else
      cart_item.quantity = 1
      cart_item.save!
    end

    @cart_items = current_user.cart_items.includes(:product)
    @cart_count = @cart_items.sum(:quantity)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.update("cart-count", @cart_count),
          turbo_stream.update("cart-items-container", partial: "shared/cart_items", locals: { cart_items: @cart_items }),
          turbo_stream.update("cart-totals", partial: "shared/cart_totals", locals: { cart_items: @cart_items })
        ]
      end
      format.html { redirect_back fallback_location: root_path, notice: "#{product.name} ajouté au panier !" }
    end
  end

  def destroy
    cart_item = current_user.cart_items.find(params[:id])
    cart_item.destroy

    @cart_items = current_user.cart_items.includes(:product)
    @cart_count = @cart_items.sum(:quantity)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.update("cart-count", @cart_count),
          turbo_stream.update("cart-items-container", partial: "shared/cart_items", locals: { cart_items: @cart_items }),
          turbo_stream.update("cart-totals", partial: "shared/cart_totals", locals: { cart_items: @cart_items })
        ]
      end
      format.html { redirect_back fallback_location: root_path }
    end
  end
end
