module Api
  module V1
    class MetricsController < ApplicationController
      skip_before_action :authenticate_user!, raise: false

      def show
        render_success({
          service: "rails-api",
          sse_active_connections: 0,
          timestamp: Time.current.iso8601
        })
      end
    end
  end
end
