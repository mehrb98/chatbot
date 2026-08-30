require "rails_helper"

RSpec.describe "Health", type: :request do
  it "returns ok" do
    get "/health"
    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body.dig("data", "status")).to eq("ok")
  end
end
