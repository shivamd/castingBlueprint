class Order < ApplicationRecord
  has_one :intake_form, dependent: :destroy
  has_one_attached :blueprint_pdf

  enum status: {
    payment_completed: 0,
    intake_pending: 1,
    intake_submitted: 2,
    blueprint_uploaded: 3,
    delivered: 4,
    refunded: 5
  }

  validates :email, :customer_name, :amount_cents, :status, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :signed_token, uniqueness: true, allow_nil: true

  # File validations
  validates :blueprint_pdf, content_type: ['application/pdf'],
                            size: { less_than: 20.megabytes },
                            if: -> { blueprint_pdf.attached? }

  def generate_signed_token(expiration_days: 7)
    self.signed_token = SecureRandom.urlsafe_base64(32)
    self.token_expires_at = expiration_days.days.from_now if expiration_days
    save!
    signed_token
  end

  def token_valid?
    return false if signed_token.blank?
    return true if token_expires_at.nil? # Unlimited access (for blueprint delivery)
    token_expires_at > Time.current
  end

  def token_expired?
    !token_valid?
  end
end
