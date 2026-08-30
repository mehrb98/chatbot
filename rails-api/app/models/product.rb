class Product < ApplicationRecord
  belongs_to :organization

  validates :name, presence: true
  validates :price_cents, numericality: { greater_than_or_equal_to: 0 }
  validates :sku, uniqueness: { scope: :organization_id }, allow_nil: true

  scope :active, -> { where(active: true) }
  scope :for_org, ->(org_id) { where(organization_id: org_id) }
end
