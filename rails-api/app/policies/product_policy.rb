class ProductPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      scope.where(organization_id: user.organization_id)
    end
  end

  def search?
    true
  end
end
