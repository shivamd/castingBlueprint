class BlueprintsController < ApplicationController
  before_action :find_order_by_token
  before_action :check_blueprint_available

  def show
    @order = @order_with_blueprint
  end

  def download
    redirect_to rails_blob_path(@order_with_blueprint.blueprint_pdf, disposition: "attachment")
  end

  private

  def find_order_by_token
    @order_with_blueprint = Order.find_by(signed_token: params[:token])

    unless @order_with_blueprint
      render 'invalid_token', status: :not_found
    end
  end

  def check_blueprint_available
    unless @order_with_blueprint&.blueprint_pdf&.attached?
      render 'not_available', status: :not_found
    end
  end
end
