require "rails_helper"

RSpec.describe "Conversations", type: :request do
  let!(:org) { Organization.create!(name: "Org A", slug: "org-a") }
  let!(:subscription) { Subscription.create!(organization: org) }
  let!(:user) { User.create!(organization: org, email: "user@example.com", password: "password123", role: :owner) }
  let!(:other_org) { Organization.create!(name: "Org B", slug: "org-b") }
  let!(:other_subscription) { Subscription.create!(organization: other_org) }
  let!(:other_user) { User.create!(organization: other_org, email: "other@example.com", password: "password123", role: :owner) }

  def auth_headers(for_user)
    token = JwtService.encode({ sub: for_user.id, org_id: for_user.organization_id, role: for_user.role }, purpose: :access)
    { "Authorization" => "Bearer #{token}" }
  end

  describe "cross-org access" do
    let!(:conversation) { Conversation.create!(user: other_user, organization: other_org, title: "Secret") }

    it "returns forbidden for another org's conversation" do
      get "/api/v1/conversations/#{conversation.id}", headers: auth_headers(user)
      expect(response).to have_http_status(:not_found).or have_http_status(:forbidden)
    end
  end

  describe "POST /api/v1/conversations" do
    it "creates a conversation scoped to user's org" do
      post "/api/v1/conversations", params: { title: "My Chat" }, headers: auth_headers(user)
      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body.dig("data", "organization_id")).to eq(org.id)
    end
  end
end
