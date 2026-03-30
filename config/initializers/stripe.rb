Stripe.api_key = ENV.fetch("STRIPE_SECRET_KEY", Rails.application.credentials.dig(:stripe, :secret_key))
