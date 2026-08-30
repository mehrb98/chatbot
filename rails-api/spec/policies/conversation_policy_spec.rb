require "rails_helper"

RSpec.describe ConversationPolicy do
  subject { described_class.new(user, conversation) }

  let(:org) { Organization.create!(name: "Test", slug: "test") }
  let(:other_org) { Organization.create!(name: "Other", slug: "other") }
  let(:user) { User.create!(organization: org, email: "u@test.com", password: "password123") }
  let(:conversation) { Conversation.create!(user: user, organization: org, title: "Chat") }

  it { is_expected.to permit_action(:show) }
  it { is_expected.to permit_action(:create) }

  context "different org" do
    let(:conversation) { Conversation.create!(user: user, organization: other_org, title: "Other") }

    it { is_expected.not_to permit_action(:show) }
  end
end
