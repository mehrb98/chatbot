class MessagePolicy < ApplicationPolicy
  def create?
    record.conversation.organization_id == user.organization_id
  end

  def stream?
    record.organization_id == user.organization_id
  end
end
