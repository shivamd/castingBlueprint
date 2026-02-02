class CreateOrders < ActiveRecord::Migration[7.0]
  def change
    create_table :orders do |t|
      t.string :email
      t.string :customer_name
      t.integer :amount_cents
      t.string :stripe_payment_intent_id
      t.string :stripe_checkout_session_id
      t.integer :status
      t.string :signed_token
      t.datetime :token_expires_at
      t.datetime :intake_submitted_at
      t.datetime :blueprint_delivered_at
      t.datetime :refunded_at

      t.timestamps
    end
    add_index :orders, :signed_token, unique: true
  end
end
