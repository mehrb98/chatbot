module Api
  module V1
    class OrdersController < ApplicationController
      before_action :authenticate_user!

      def show
        order = policy_scope(Order).find(params[:id])
        authorize order
        render_success(serialize_order(order))
      end

      def create
        order = Order.new(organization: current_user.organization, user: current_user)
        authorize order

        result = ::Orders::PlaceOrder.call(user: current_user, params: params.permit!.to_h)
        return render_errors(result.errors) if result.failure?

        render_success(result.data, status: :created)
      end

      private

      def serialize_order(order)
        {
          id: order.id,
          status: order.status,
          total_cents: order.total_cents,
          line_items: order.line_items,
          created_at: order.created_at
        }
      end
    end
  end
end
