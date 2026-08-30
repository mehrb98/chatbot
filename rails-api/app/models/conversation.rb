class Conversation < ApplicationRecord
  belongs_to :user
  belongs_to :organization
  has_many :messages, -> { order(created_at: :asc) }, dependent: :destroy, inverse_of: :conversation

  enum :status, { active: 0, archived: 1 }

  validates :title, presence: true
end
