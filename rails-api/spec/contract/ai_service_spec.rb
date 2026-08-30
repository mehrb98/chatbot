require "rails_helper"

RSpec.describe "AI contract", type: :request do
  it "ai-service env template uses RAG_DATABASE_URL not business credentials" do
    ai_env_path = Rails.root.join("..", "ai-service", ".env.example").expand_path
    skip "ai-service .env.example not available in container" unless File.exist?(ai_env_path)

    ai_env = File.read(ai_env_path)
    expect(ai_env).not_to include("chatbot_password")
    expect(ai_env).to include("RAG_DATABASE_URL")
  end

  it "TOOL_MAP whitelist is frozen and explicit" do
    expect(AI::DispatchToolCall::TOOL_MAP.keys).to contain_exactly("search_products", "create_order")
  end
end
