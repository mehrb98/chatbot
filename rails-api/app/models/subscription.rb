class Subscription < ApplicationRecord
  belongs_to :organization

  enum :status, { active: 0, cancelled: 1, past_due: 2 }

  validates :plan, presence: true
end
