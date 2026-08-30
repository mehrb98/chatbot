class Message < ApplicationRecord
  belongs_to :conversation
  belongs_to :organization

  enum :role, { user: 0, assistant: 1, system: 2, tool: 3 }

  validates :content, presence: true
end
