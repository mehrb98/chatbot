class AuditLog < ApplicationRecord
  belongs_to :organization

  validates :action, presence: true
  validates :actor_type, presence: true

  before_update { raise ActiveRecord::ReadOnlyRecord, "AuditLog is append-only" }
  before_destroy { raise ActiveRecord::ReadOnlyRecord, "AuditLog is append-only" }
end
