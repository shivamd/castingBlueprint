class IntakeForm < ApplicationRecord
  belongs_to :order

  has_many_attached :headshots
  has_one_attached :resume

  validates :full_name, :email, :phone, :location, :acting_goals, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }

  # File validations
  validates :resume, content_type: ['application/pdf'],
                     size: { less_than: 10.megabytes }
  validates :headshots, content_type: ['image/png', 'image/jpg', 'image/jpeg'],
                        size: { less_than: 5.megabytes }
end
