require "rails_helper"

RSpec.describe "Auth", type: :request do
  describe "POST /api/v1/auth/register" do
    it "creates a user and organization" do
      post "/api/v1/auth/register", params: {
        email: "new@example.com",
        password: "password123",
        org_name: "Acme Corp"
      }

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.dig("data", "email")).to eq("new@example.com")
      expect(body.dig("data", "organization", "name")).to eq("Acme Corp")
    end
  end

  describe "POST /api/v1/auth/login" do
    let!(:user) do
      org = Organization.create!(name: "Test Org", slug: "test-org")
      Subscription.create!(organization: org, plan: "free")
      User.create!(organization: org, email: "login@example.com", password: "password123", role: :owner)
    end

    it "returns user data on valid credentials" do
      post "/api/v1/auth/login", params: { email: "login@example.com", password: "password123" }
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).dig("data", "email")).to eq("login@example.com")
    end

    it "returns unauthorized on invalid credentials" do
      post "/api/v1/auth/login", params: { email: "login@example.com", password: "wrong" }
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
