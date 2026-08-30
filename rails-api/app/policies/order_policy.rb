class OrderPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      scope.where(organization_id: user.organization_id)
    end
  end

  def show?
    record.organization_id == user.organization_id
  end

  def create?
    user.organization_id == record.organization_id
  end
end
