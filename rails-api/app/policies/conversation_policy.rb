class ConversationPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      scope.where(organization_id: user.organization_id)
    end
  end

  def index?
    true
  end

  def show?
    same_org?
  end

  def create?
    true
  end

  def update?
    same_org?
  end

  def destroy?
    same_org? && (user.admin? || user.owner?)
  end

  private

  def same_org?
    record.organization_id == user.organization_id
  end
end
