"""LangGraph chat state."""

from typing import Any, Literal, TypedDict


class UserContext(TypedDict):
    user_id: int
    org_id: int
    role: str
    entitlements: list[str]


class ChatMessage(TypedDict):
    role: Literal["user", "assistant", "system", "tool"]
    content: str


class ChatState(TypedDict, total=False):
    messages: list[ChatMessage]
    user_context: UserContext
    turn_id: str
    intent: str
    retrieved_context: list[str]
    tool_results: list[dict[str, Any]]
    response: str
    pending_tool: dict[str, Any] | None
