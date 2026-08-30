module Api
  module V1
    module Internal
      module AI
        class ToolCallsController < ApplicationController
          include ServiceAuthenticatable

          skip_before_action :authenticate_user!, raise: false
          before_action :authenticate_service_token!

          def create
            authorize service_user, :execute?, policy_class: ToolCallPolicy

            if params[:turn_id].to_s != service_turn_id.to_s
              return render_errors("Turn ID mismatch", status: :forbidden)
            end

            result = ::AI::DispatchToolCall.call(
              user: service_user,
              tool_name: params[:tool_name],
              params: params[:params]&.to_unsafe_h || {},
              turn_id: params[:turn_id]
            )

            if result.success?
              render_success(result.data)
            else
              render_errors(result.errors, status: :unprocessable_entity)
            end
          end

          private

          def pundit_user
            service_user
          end
        end
      end
    end
  end
end
