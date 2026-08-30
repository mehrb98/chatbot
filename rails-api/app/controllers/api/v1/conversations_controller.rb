module Api
  module V1
    class ConversationsController < ApplicationController
      before_action :authenticate_user!

      def index
        conversations = policy_scope(Conversation).order(updated_at: :desc)
        render_success(conversations.map { |c| serialize_conversation(c) })
      end

      def show
        conversation = policy_scope(Conversation).find(params[:id])
        authorize conversation
        render_success(serialize_conversation(conversation, include_messages: true))
      end

      def create
        result = ::Conversations::Create.call(user: current_user, title: params[:title])
        return render_errors(result.errors) if result.failure?

        authorize result.conversation
        render_success(serialize_conversation(result.conversation), status: :created)
      end

      private

      def serialize_conversation(conversation, include_messages: false)
        data = {
          id: conversation.id,
          title: conversation.title,
          status: conversation.status,
          organization_id: conversation.organization_id,
          created_at: conversation.created_at,
          updated_at: conversation.updated_at
        }
        if include_messages
          data[:messages] = conversation.messages.map { |m| serialize_message(m) }
        end
        data
      end

      def serialize_message(message)
        {
          id: message.id,
          role: message.role,
          content: message.content,
          tool_calls: message.tool_calls,
          created_at: message.created_at
        }
      end
    end
  end
end
