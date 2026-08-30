class User < ApplicationRecord
  has_secure_password

  belongs_to :organization
  has_many :conversations, dependent: :destroy
  has_many :orders, dependent: :destroy

  enum :role, { member: 0, admin: 1, owner: 2 }

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, if: -> { password.present? }

  def entitlements
    organization.subscription&.entitlements || []
  end
end
