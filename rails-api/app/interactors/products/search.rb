module Products
  class Search
    include Interactor

    def call
      user = context.user
      query = context.params["query"].to_s.strip

      scope = ProductPolicy::Scope.new(user, Product.active.for_org(user.organization_id)).resolve
      products = if query.present?
        scope.where("name ILIKE ? OR description ILIKE ?", "%#{query}%", "%#{query}%")
      else
        scope.limit(10)
      end

      context.data = products.map { |p| serialize_product(p) }
    end

    private

    def serialize_product(product)
      {
        id: product.id,
        name: product.name,
        description: product.description,
        price_cents: product.price_cents,
        sku: product.sku
      }
    end
  end
end
