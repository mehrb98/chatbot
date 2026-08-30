org = Organization.find_or_create_by!(slug: "demo-org") do |o|
  o.name = "Demo Organization"
end

Subscription.find_or_create_by!(organization: org) do |s|
  s.plan = "pro"
  s.status = :active
  s.entitlements = %w[chat product_search create_order rag]
end

user = User.find_or_create_by!(email: "demo@example.com") do |u|
  u.organization = org
  u.password = "password123"
  u.role = :owner
end

products = [
  { name: "Wireless Headphones", description: "Noise-cancelling over-ear headphones", price_cents: 9999, sku: "WH-001" },
  { name: "Smart Watch", description: "Fitness tracking smartwatch", price_cents: 19999, sku: "SW-001" },
  { name: "USB-C Hub", description: "7-in-1 USB-C adapter", price_cents: 4999, sku: "HUB-001" }
]

products.each do |attrs|
  Product.find_or_create_by!(organization: org, sku: attrs[:sku]) do |p|
    p.assign_attributes(attrs)
  end
end

conversation = Conversation.find_or_create_by!(user: user, organization: org, title: "Welcome Chat") do |c|
  c.status = :active
end

unless conversation.messages.exists?
  conversation.messages.create!(
    organization: org,
    role: :assistant,
    content: "Hello! I'm your AI assistant. Ask me about products or place an order."
  )
end

AI::IndexDocumentJob.perform_later(
  organization_id: org.id,
  document_id: SecureRandom.uuid,
  content: "Our store sells wireless headphones, smart watches, and USB-C hubs. Free shipping on orders over $50.",
  metadata: { source: "seed" }
)

puts "Seeded: demo@example.com / password123"
