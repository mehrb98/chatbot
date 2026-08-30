class Order < ApplicationRecord
  belongs_to :organization
  belongs_to :user
  has_many :payments, dependent: :destroy

  enum :status, { pending: 0, confirmed: 1, cancelled: 2, fulfilled: 3 }

  validates :total_cents, numericality: { greater_than_or_equal_to: 0 }
end
