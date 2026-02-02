Rails.application.routes.draw do
  devise_for :admin_users

  # Root will serve the sales page
  root "pages#home"

  # Checkout flow
  post 'checkout', to: 'checkouts#create'
  get 'checkout/success', to: 'checkouts#success', as: :checkout_success
  get 'checkout/cancel', to: 'checkouts#cancel', as: :checkout_cancel

  # Webhooks
  post 'webhooks/stripe', to: 'webhooks#stripe'

  # Intake form (magic link)
  get 'intake/:token', to: 'intake_forms#show', as: :intake_form
  post 'intake/:token', to: 'intake_forms#create'
  get 'intake-submitted', to: 'intake_forms#submitted', as: :intake_submitted
  get 'intake-already-submitted', to: 'intake_forms#already_submitted', as: :intake_already_submitted

  # Blueprint access (magic link)
  get 'blueprint/:token', to: 'blueprints#show', as: :blueprint
  get 'blueprint/:token/download', to: 'blueprints#download', as: :blueprint_download

  # Admin interface
  namespace :admin do
    root to: 'orders#index'

    resources :orders, only: [:index, :show] do
      member do
        post :upload_blueprint
        post :send_delivery_email
        post :issue_refund
      end
    end
  end
end
