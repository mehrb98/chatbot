"""LangGraph chatbot orchestration."""

import json
import logging
from typing import Any, AsyncIterator

import redis.asyncio as aioredis

from app.agents.chatbot.nodes.call_tool import call_tool
from app.agents.chatbot.nodes.decide import decide
from app.agents.chatbot.nodes.respond import stream_response
from app.agents.chatbot.nodes.retrieve import retrieve
from app.agents.chatbot.nodes.understand import understand
from app.agents.chatbot.state import ChatState
from app.config.settings import settings

logger = logging.getLogger(__name__)


async def _get_redis() -> aioredis.Redis:
    return aioredis.from_url(settings.redis_url, decode_responses=True)


async def save_state(turn_id: str, state: ChatState) -> None:
    redis = await _get_redis()
    try:
        await redis.setex(f"turn:{turn_id}", 3600, json.dumps(state, default=str))
    finally:
        await redis.aclose()


async def load_state(turn_id: str) -> ChatState | None:
    redis = await _get_redis()
    try:
        data = await redis.get(f"turn:{turn_id}")
        return json.loads(data) if data else None
    finally:
        await redis.aclose()


def route_after_decide(state: ChatState) -> str:
    if state.get("pending_tool"):
        return "call_tool"
    return "respond"


async def run_graph(
    initial_state: ChatState,
    service_token: str,
) -> AsyncIterator[dict[str, Any]]:
    """Run the chatbot graph and yield SSE events."""
    state: ChatState = dict(initial_state)
    turn_id = state.get("turn_id", "")

    yield {"event": "status", "data": {"step": "understand"}}
    state = await understand(state)
    await save_state(turn_id, state)

    yield {"event": "status", "data": {"step": "retrieve"}}
    state = await retrieve(state)
    await save_state(turn_id, state)

    yield {"event": "status", "data": {"step": "decide"}}
    state = await decide(state)
    await save_state(turn_id, state)

    if state.get("pending_tool"):
        yield {"event": "tool_call", "data": state["pending_tool"]}
        state = await call_tool(state, service_token)
        await save_state(turn_id, state)
        yield {"event": "tool_result", "data": state.get("tool_results", [])[-1]}

    yield {"event": "status", "data": {"step": "respond"}}
    full_response = ""
    async for token in stream_response(state):
        full_response += token
        yield {"event": "token", "data": {"content": token}}

    state["response"] = full_response
    await save_state(turn_id, state)
    yield {"event": "done", "data": {"content": full_response, "tool_results": state.get("tool_results", [])}}
