class PaymentsController < ApplicationController
  skip_before_action :verify_authenticity_token, only: [:webhook]

  def webhook
    payload    = request.body.read
    sig_header = request.env["HTTP_STRIPE_SIGNATURE"]
    webhook_secret = ENV.fetch("STRIPE_WEBHOOK_SECRET", Rails.application.credentials.dig(:stripe, :webhook_secret))

    begin
      event = Stripe::Webhook.construct_event(payload, sig_header, webhook_secret)
    rescue JSON::ParserError
      render json: { error: "Invalid payload" }, status: :bad_request and return
    rescue Stripe::SignatureVerificationError
      render json: { error: "Invalid signature" }, status: :bad_request and return
    end

    case event["type"]
    when "checkout.session.completed"
      session = event["data"]["object"]
      order = Order.find_by(stripe_session_id: session["id"])
      if order
        order.update!(
          stripe_payment_intent_id: session["payment_intent"],
          stripe_payment_status:    "paid",
          status:                   "confirmed"
        )
        # Vider le panier de l'utilisateur
        order.user.cart_items.destroy_all
      end
    when "checkout.session.expired"
      session = event["data"]["object"]
      order = Order.find_by(stripe_session_id: session["id"])
      order&.update!(status: "cancelled")
    end

    render json: { received: true }
  end
end
