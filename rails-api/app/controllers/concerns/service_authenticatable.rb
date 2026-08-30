module ServiceAuthenticatable
  extend ActiveSupport::Concern

  private

  def authenticate_service_token!
    token = request.headers["Authorization"]&.remove("Bearer ")&.strip
    @service_payload = JwtService.decode(token, purpose: :service)
  rescue JwtService::Error
    render_errors("Invalid service token", status: :unauthorized)
  end

  def service_user
    @service_user ||= User.find(@service_payload["sub"])
  end

  def service_org_id
    @service_payload["org_id"]
  end

  def service_turn_id
    @service_payload["turn_id"]
  end
end
