module Conversations
  class Create
    include Interactor

    def call
      conversation = context.user.conversations.create!(
        organization: context.user.organization,
        title: context.title || "New conversation"
      )
      context.conversation = conversation
    rescue ActiveRecord::RecordInvalid => e
      context.fail!(errors: e.record.errors.full_messages)
    end
  end
end
