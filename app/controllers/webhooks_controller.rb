class WebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token

  def stripe
    payload = request.body.read
    sig_header = request.env['HTTP_STRIPE_SIGNATURE']
    endpoint_secret = Rails.application.credentials.dig(:stripe, :webhook_secret)

    begin
      event = Stripe::Webhook.construct_event(payload, sig_header, endpoint_secret)
    rescue JSON::ParserError => e
      render json: { error: 'Invalid payload' }, status: 400
      return
    rescue Stripe::SignatureVerificationError => e
      render json: { error: 'Invalid signature' }, status: 400
      return
    end

    case event.type
    when 'checkout.session.completed'
      handle_checkout_completed(event.data.object)
    end

    render json: { received: true }, status: 200
  end

  private

  def handle_checkout_completed(session)
    # Create order
    order = Order.create!(
      email: session.customer_email,
      customer_name: session.metadata.customer_name,
      amount_cents: session.amount_total,
      stripe_payment_intent_id: session.payment_intent,
      stripe_checkout_session_id: session.id,
      status: :intake_pending
    )

    # Generate magic token (7 days expiration for intake)
    order.generate_signed_token(expiration_days: 7)

    # Send intake form email
    OrderMailer.intake_form_link(order).deliver_later
  rescue => e
    Rails.logger.error "Error processing checkout: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
  end
end
