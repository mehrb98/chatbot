module AI
  class SummarizeConversationJob < ApplicationJob
    queue_as :default

    retry_on StandardError, wait: :polynomially_longer, attempts: 3

    def perform(conversation_id:)
      conversation = Conversation.find(conversation_id)
      messages = conversation.messages.order(:created_at).last(20)
      summary = messages.map { |m| "#{m.role}: #{m.content.truncate(200)}" }.join("\n")
      conversation.update!(summary: summary.truncate(2000))
    end
  end
end
