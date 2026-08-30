class ToolCallPolicy < ApplicationPolicy
  def execute?
    user.present?
  end
end
