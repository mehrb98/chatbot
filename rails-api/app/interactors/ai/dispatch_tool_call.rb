module AI
  class DispatchToolCall
    include Interactor

    TOOL_MAP = {
      "search_products" => Products::Search,
      "create_order" => Orders::PlaceOrder
    }.freeze

    def call
      tool_name = context.tool_name
      interactor_class = TOOL_MAP[tool_name]
      unless interactor_class
        context.fail!(errors: [ "Unknown tool: #{tool_name}" ])
      end

      user = context.user
      unless ToolCallPolicy.new(user, nil).execute?
        context.fail!(errors: [ "Unauthorized tool execution" ])
      end

      result = interactor_class.call(
        user: user,
        params: context.params || {},
        turn_id: context.turn_id
      )

      AuditLog.create!(
        organization_id: user.organization_id,
        actor_type: "User",
        actor_id: user.id,
        action: "ai_tool_call:#{tool_name}",
        params: { tool_name: tool_name, params: context.params, turn_id: context.turn_id },
        result: result.success? ? { data: result.data } : { errors: result.errors },
        turn_id: context.turn_id
      )

      if result.success?
        context.data = result.data
      else
        context.fail!(errors: result.errors)
      end
    end
  end
end
