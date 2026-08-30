"""Tool execution node — calls Rails internal API."""

import logging

from app.agents.chatbot.state import ChatState
from app.tools.dispatch import dispatch_tool

logger = logging.getLogger(__name__)


async def call_tool(state: ChatState, service_token: str) -> ChatState:
    pending = state.get("pending_tool")
    if not pending:
        return state

    user_context = state.get("user_context", {})
    turn_id = state.get("turn_id", "")

    try:
        result = await dispatch_tool(
            tool_name=pending["tool_name"],
            params=pending.get("params", {}),
            user_context=user_context,
            service_token=service_token,
            turn_id=turn_id,
        )
    except Exception as exc:
        logger.exception("Tool call failed")
        result = {"error": str(exc)}

    tool_results = list(state.get("tool_results", []))
    tool_results.append({"tool": pending["tool_name"], "result": result})

    return {**state, "tool_results": tool_results, "pending_tool": None}
