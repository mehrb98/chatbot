module Authenticatable
  extend ActiveSupport::Concern

  included do
    attr_reader :current_user
  end

  private

  def authenticate_user!
    token = cookies.encrypted[:access_token] || bearer_token
    payload = JwtService.decode(token, purpose: :access)
    @current_user = User.find(payload["sub"])
  rescue JwtService::Error, ActiveRecord::RecordNotFound
    render_errors("Unauthorized", status: :unauthorized)
  end

  def bearer_token
    request.headers["Authorization"]&.remove("Bearer ")&.strip
  end

  def set_auth_cookies(access_token, refresh_token)
    cookie_options = {
      httponly: true,
      secure: Rails.env.production?,
      same_site: :lax
    }
    cookies.encrypted[:access_token] = cookie_options.merge(value: access_token, expires: 15.minutes.from_now)
    cookies.encrypted[:refresh_token] = cookie_options.merge(value: refresh_token, expires: 7.days.from_now)
  end

  def clear_auth_cookies
    cookies.delete(:access_token)
    cookies.delete(:refresh_token)
  end
end
