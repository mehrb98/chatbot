module Orders
  class PlaceOrder
    include Interactor

    def call
      user = context.user
      line_items = context.params["line_items"] || context.params["items"] || []

      if line_items.empty?
        product = Product.for_org(user.organization_id).active.first
        line_items = [ { product_id: product&.id, quantity: 1 } ] if product
      end

      total = line_items.sum do |item|
        product = Product.for_org(user.organization_id).find_by(id: item["product_id"])
        (product&.price_cents || 0) * (item["quantity"] || 1).to_i
      end

      order = Order.create!(
        organization: user.organization,
        user: user,
        status: :pending,
        total_cents: total,
        line_items: line_items
      )

      unless OrderPolicy.new(user, order).create?
        order.destroy!
        context.fail!(errors: [ "Not authorized to create order" ])
      end

      context.data = {
        id: order.id,
        status: order.status,
        total_cents: order.total_cents,
        line_items: order.line_items
      }
    rescue ActiveRecord::RecordInvalid => e
      context.fail!(errors: e.record.errors.full_messages)
    end
  end
end
