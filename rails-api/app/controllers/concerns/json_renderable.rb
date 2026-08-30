module JsonRenderable
  extend ActiveSupport::Concern

  def render_success(data = nil, meta: {}, status: :ok)
    render json: { data: data, errors: [], meta: meta }, status: status
  end

  def render_errors(errors, status: :unprocessable_entity, meta: {})
    error_list = Array(errors).map { |e| e.is_a?(String) ? { detail: e } : e }
    render json: { data: nil, errors: error_list, meta: meta }, status: status
  end
end
