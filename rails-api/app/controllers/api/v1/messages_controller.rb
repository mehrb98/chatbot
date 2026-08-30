module Api
  module V1
    class MessagesController < ApplicationController
      include ActionController::Live

      before_action :authenticate_user!, except: []
      before_action :set_conversation

      def create
        authorize @conversation, :show?

        result = ::Messages::Create.call(conversation: @conversation, content: params[:content])
        return render_errors(result.errors) if result.failure?

        render_success(serialize_message(result.message), status: :created)
      end

      def stream
        authorize @conversation, :show?

        last_user_message = @conversation.messages.where(role: :user).order(:created_at).last
        return render_errors("No user message to respond to", status: :unprocessable_entity) unless last_user_message

        response.headers["Content-Type"] = "text/event-stream"
        response.headers["Cache-Control"] = "no-cache"
        response.headers["X-Accel-Buffering"] = "no"

        use_ai = ENV.fetch("USE_AI_SERVICE", "true") == "true"

        if use_ai && llm_configured?
          stream_ai_turn(last_user_message)
        else
          stream_echo_turn(last_user_message)
        end
      ensure
        response.stream.close unless response.stream.closed?
      end

      private

      def set_conversation
        @conversation = policy_scope(Conversation).find(params[:conversation_id])
      end

      def stream_echo_turn(user_message)
        result = ::Messages::StreamEcho.call(user_message: user_message)
        result.tokens.each do |token|
          response.stream.write("event: token\ndata: #{ { content: token }.to_json }\n\n")
          sleep 0.02
        end

        assistant = @conversation.messages.create!(
          organization: @conversation.organization,
          role: :assistant,
          content: result.full_response
        )
        response.stream.write("event: done\ndata: #{ { message_id: assistant.id }.to_json }\n\n")
      end

      def stream_ai_turn(_user_message)
        turn_id = SecureRandom.uuid

        token_result = ::AI::IssueServiceToken.call(user: current_user, turn_id: turn_id)
        raise token_result.errors.join(", ") if token_result.failure?

        ai_url = ENV.fetch("AI_SERVICE_URL", "http://localhost:8000")
        uri = URI("#{ai_url}/agents/chatbot/run")

        messages = @conversation.messages.order(:created_at).map { |m| { role: m.role, content: m.content } }
        payload = {
          messages: messages,
          user_context: {
            user_id: current_user.id,
            org_id: current_user.organization_id,
            role: current_user.role,
            entitlements: current_user.entitlements
          },
          turn_id: turn_id
        }

        full_response = ""
        tool_calls = []

        Net::HTTP.start(uri.host, uri.port, read_timeout: 120, open_timeout: 10) do |http|
          request = Net::HTTP::Post.new(uri)
          request["Content-Type"] = "application/json"
          request["Authorization"] = "Bearer #{token_result.service_token}"
          request["Accept"] = "text/event-stream"
          request.body = payload.to_json

          http.request(request) do |ai_response|
            raise "AI service error: #{ai_response.code}" unless ai_response.is_a?(Net::HTTPSuccess)

            buffer = ""
            current_event = nil
            ai_response.read_body do |chunk|
              buffer += chunk
              while (line = buffer.slice!(/.*\n/))
                line = line.strip
                next if line.blank?

                if line.start_with?("event:")
                  current_event = line.delete_prefix("event:").strip
                elsif line.start_with?("data:") && current_event
                  data = JSON.parse(line.delete_prefix("data:").strip)
                  response.stream.write("event: #{current_event}\ndata: #{data.to_json}\n\n")

                  case current_event
                  when "token"
                    full_response += data["content"].to_s
                  when "tool_call"
                    tool_calls << data
                  end
                end
              end
            end
          end
        end

        assistant = @conversation.messages.create!(
          organization: @conversation.organization,
          role: :assistant,
          content: full_response,
          tool_calls: tool_calls,
          turn_id: turn_id
        )
        response.stream.write("event: done\ndata: #{ { message_id: assistant.id }.to_json }\n\n")
      rescue StandardError => e
        response.stream.write("event: error\ndata: #{ { message: e.message }.to_json }\n\n")
      end

      def llm_configured?
        ENV["ANTHROPIC_API_KEY"].present? ||
          ENV["OPENAI_API_KEY"].present? ||
          ENV.fetch("LLM_PROVIDER", "") == "ollama"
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
