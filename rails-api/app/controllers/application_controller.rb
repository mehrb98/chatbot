class ApplicationController < ActionController::API
  include ActionController::Cookies
  include Pundit::Authorization
  include JsonRenderable
  include Authenticatable

  rescue_from Pundit::NotAuthorizedError, with: :not_authorized
  rescue_from ActiveRecord::RecordNotFound, with: :not_found

  private

  def not_authorized
    render_errors("Forbidden", status: :forbidden)
  end

  def not_found
    render_errors("Not found", status: :not_found)
  end
end
