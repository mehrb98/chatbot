Rswag::Ui.configure do |c|
  c.swagger_endpoint "/api-docs/v1/swagger.yaml", "Chatbot API V1"
  c.config_object["deepLinking"] = true
  c.config_object["displayRequestDuration"] = true
end
