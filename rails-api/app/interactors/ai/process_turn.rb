require "net/http"
require "uri"

module AI
  class ProcessTurn
    include Interactor::Organizer

    organize AI::IssueServiceToken

    around do |interactor|
      interactor.call
    rescue StandardError => e
      context.fail!(errors: [ e.message ])
    end

    def call
      super
      stream_from_ai_service
    end

    private

    def stream_from_ai_service
      user = context.user
      conversation = context.conversation
      turn_id = context.turn_id || SecureRandom.uuid
      context.turn_id = turn_id

      messages = conversation.messages.order(:created_at).map do |m|
        { role: m.role, content: m.content }
      end

      payload = {
        messages: messages,
        user_context: {
          user_id: user.id,
          org_id: user.organization_id,
          role: user.role,
          entitlements: user.entitlements
        },
        turn_id: turn_id
      }

      ai_url = ENV.fetch("AI_SERVICE_URL", "http://localhost:8000")
      uri = URI("#{ai_url}/agents/chatbot/run")

      context.events = []
      context.full_response = ""
      context.tool_calls = []

      Net::HTTP.start(uri.host, uri.port, read_timeout: 120, open_timeout: 10) do |http|
        request = Net::HTTP::Post.new(uri)
        request["Content-Type"] = "application/json"
        request["Authorization"] = "Bearer #{context.service_token}"
        request["Accept"] = "text/event-stream"
        request.body = payload.to_json

        http.request(request) do |response|
          raise "AI service error: #{response.code}" unless response.is_a?(Net::HTTPSuccess)

          buffer = ""
          response.read_body do |chunk|
            buffer += chunk
            while (line = buffer.slice!(/.*\n/))
              process_sse_line(line.strip, context)
            end
          end
        end
      end

      context.assistant_message = conversation.messages.create!(
        organization: conversation.organization,
        role: :assistant,
        content: context.full_response,
        tool_calls: context.tool_calls,
        turn_id: turn_id
      )
    end

    def process_sse_line(line, context)
      return if line.blank?

      if line.start_with?("event:")
        @current_event = line.delete_prefix("event:").strip
      elsif line.start_with?("data:") && @current_event
        data = JSON.parse(line.delete_prefix("data:").strip)
        context.events << { event: @current_event, data: data }

        case @current_event
        when "token"
          context.full_response += data["content"].to_s
        when "tool_call"
          context.tool_calls << data
        end
      end
    end
  end
end
