"""Chat run endpoint with SSE streaming."""

import json
import logging
from typing import Any

from fastapi import APIRouter, Request
from pydantic import BaseModel
from sse_starlette.sse import EventSourceResponse

from app.tools.dispatch import sanitize_service_token

from app.agents.chatbot.graph import run_graph
from app.agents.chatbot.state import ChatMessage, UserContext

logger = logging.getLogger(__name__)
router = APIRouter(tags=["chat"])


class RunRequest(BaseModel):
    messages: list[ChatMessage]
    user_context: UserContext
    turn_id: str


@router.post("/chatbot/run")
async def run_chatbot(
    body: RunRequest,
    request: Request,
) -> EventSourceResponse:
    auth_header = request.headers.get("Authorization", "")
    service_token = sanitize_service_token(auth_header.removeprefix("Bearer "))
    if not service_token:
        logger.warning("Missing Authorization header on chatbot run request")

    initial_state = {
        "messages": [m.model_dump() if hasattr(m, "model_dump") else dict(m) for m in body.messages],
        "user_context": body.user_context.model_dump() if hasattr(body.user_context, "model_dump") else dict(body.user_context),
        "turn_id": body.turn_id,
        "retrieved_context": [],
        "tool_results": [],
        "pending_tool": None,
    }

    async def event_generator():
        try:
            async for event in run_graph(initial_state, service_token):
                yield {
                    "event": event["event"],
                    "data": json.dumps(event["data"]),
                }
        except Exception as exc:
            logger.exception("Graph execution failed")
            yield {
                "event": "error",
                "data": json.dumps({"message": str(exc)}),
            }

    return EventSourceResponse(event_generator())
