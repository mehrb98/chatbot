module AI
  class IndexDocumentJob < ApplicationJob
    queue_as :default

    retry_on StandardError, wait: :polynomially_longer, attempts: 3

    def perform(organization_id:, document_id:, content:, metadata: {})
      ai_url = ENV.fetch("AI_SERVICE_URL", "http://localhost:8000")
      uri = URI("#{ai_url}/rag/index")

      Net::HTTP.post(
        uri,
        {
          org_id: organization_id,
          document_id: document_id,
          content: content,
          metadata: metadata
        }.to_json,
        "Content-Type" => "application/json"
      )
    end
  end
end
