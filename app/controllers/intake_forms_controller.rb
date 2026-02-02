class IntakeFormsController < ApplicationController
  before_action :find_order_by_token, only: [:show, :create]
  before_action :check_token_validity, only: [:show, :create]
  before_action :check_already_submitted, only: [:show, :create]

  def show
    @intake_form = @order.intake_form || @order.build_intake_form
  end

  def create
    @intake_form = @order.build_intake_form(intake_form_params)

    if @intake_form.save
      @order.update!(status: :intake_submitted, intake_submitted_at: Time.current)

      # Notify admin
      AdminMailer.new_intake_submitted(@order).deliver_later

      redirect_to intake_submitted_path
    else
      render :show, status: :unprocessable_entity
    end
  end

  def submitted
    # Success page after intake submission
  end

  private

  def find_order_by_token
    @order = Order.find_by(signed_token: params[:token])

    unless @order
      render 'invalid_token', status: :not_found
    end
  end

  def check_token_validity
    if @order.token_expired?
      render 'token_expired', status: :forbidden
    end
  end

  def check_already_submitted
    if @order.intake_form.present?
      redirect_to intake_already_submitted_path
    end
  end

  def intake_form_params
    params.require(:intake_form).permit(
      :full_name, :email, :phone, :location,
      :acting_goals, :special_skills, :current_representation,
      :union_status, :training_history, :physical_stats, :credits,
      headshots: [], resume: nil
    )
  end
end
