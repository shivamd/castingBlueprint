class Admin::OrdersController < Admin::BaseController
  before_action :set_order, only: [:show, :upload_blueprint, :send_delivery_email, :issue_refund]

  def index
    @orders = Order.includes(:intake_form).order(created_at: :desc)

    # Filter by status if provided
    if params[:status].present?
      @orders = @orders.where(status: params[:status])
    end

    @orders = @orders.page(params[:page]).per(25) if defined?(Kaminari)
  end

  def show
    @intake_form = @order.intake_form
  end

  def upload_blueprint
    if params[:blueprint_pdf].present?
      @order.blueprint_pdf.attach(params[:blueprint_pdf])
      @order.update!(status: :blueprint_uploaded)

      redirect_to admin_order_path(@order), notice: 'Blueprint uploaded successfully.'
    else
      redirect_to admin_order_path(@order), alert: 'Please select a PDF file.'
    end
  end

  def send_delivery_email
    unless @order.blueprint_pdf.attached?
      redirect_to admin_order_path(@order), alert: 'Cannot send delivery email - no blueprint uploaded.'
      return
    end

    # Generate permanent magic token (no expiration)
    @order.generate_signed_token(expiration_days: nil)
    @order.update!(status: :delivered, blueprint_delivered_at: Time.current)

    # Send delivery email
    OrderMailer.blueprint_delivery(@order).deliver_later

    redirect_to admin_order_path(@order), notice: 'Delivery email sent successfully.'
  end

  def issue_refund
    begin
      # Process Stripe refund
      refund = Stripe::Refund.create({
        payment_intent: @order.stripe_payment_intent_id,
      })

      @order.update!(status: :refunded, refunded_at: Time.current)

      redirect_to admin_order_path(@order), notice: "Refund processed successfully (#{refund.id})."
    rescue Stripe::StripeError => e
      redirect_to admin_order_path(@order), alert: "Refund failed: #{e.message}"
    end
  end

  private

  def set_order
    @order = Order.find(params[:id])
  end
end
