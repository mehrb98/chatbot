"""Tool dispatch to Rails internal API."""

import logging
from typing import Any

import httpx

from app.config.settings import settings

logger = logging.getLogger(__name__)

TOOL_WHITELIST = {"search_products", "create_order"}


def sanitize_service_token(token: str) -> str:
    """Remove whitespace/newlines — invalid in HTTP Authorization headers."""
    return "".join(str(token).split())


async def dispatch_tool(
    tool_name: str,
    params: dict[str, Any],
    user_context: dict[str, Any],
    service_token: str,
    turn_id: str,
) -> dict[str, Any]:
    if tool_name not in TOOL_WHITELIST:
        raise ValueError(f"Unknown tool: {tool_name}")

    token = sanitize_service_token(service_token)
    if not token:
        raise ValueError("Missing service token for tool call")

    async with httpx.AsyncClient(timeout=30.0) as client:
        response = await client.post(
            f"{settings.rails_api_url}/api/v1/internal/ai/tool_calls",
            json={
                "tool_name": tool_name,
                "params": params,
                "turn_id": turn_id,
            },
            headers={"Authorization": f"Bearer {token}"},
        )
        response.raise_for_status()
        body = response.json()
        # Rails wraps payloads as { data, errors, meta }; expose data to the graph.
        if isinstance(body, dict) and "data" in body and "errors" in body:
            return body["data"] if body["errors"] in ([], None) else body
        return body
