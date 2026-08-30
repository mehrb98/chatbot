module Messages
  class Create
    include Interactor

    def call
      conversation = context.conversation
      message = conversation.messages.create!(
        organization: conversation.organization,
        role: :user,
        content: context.content
      )
      context.message = message
    rescue ActiveRecord::RecordInvalid => e
      context.fail!(errors: e.record.errors.full_messages)
    end
  end
end
