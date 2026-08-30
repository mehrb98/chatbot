class HealthController < ApplicationController
  skip_before_action :authenticate_user!, raise: false

  def show
    render_success({ status: "ok", service: "rails-api" })
  end
end
