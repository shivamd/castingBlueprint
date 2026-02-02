class CheckoutsController < ApplicationController
  skip_before_action :verify_authenticity_token, only: [:create]

  def create
    session = Stripe::Checkout::Session.create(
      mode: 'payment',
      line_items: [{
        price_data: {
          currency: 'usd',
          unit_amount: 19900, # $199.00
          product_data: {
            name: 'Casting Blueprint',
            description: 'Personalized acting career blueprint with strategic guidance'
          }
        },
        quantity: 1
      }],
      customer_email: params[:email],
      success_url: checkout_success_url,
      cancel_url: checkout_cancel_url,
      metadata: {
        customer_name: params[:customer_name]
      }
    )

    redirect_to session.url, allow_other_host: true
  rescue Stripe::StripeError => e
    Rails.logger.error "Stripe checkout error: #{e.message}"
    redirect_to root_path, alert: "Payment processing error. Please try again."
  end

  def success
    # Placeholder - actual processing happens in webhook
  end

  def cancel
    # User cancelled checkout
  end
end
