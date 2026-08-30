"""Decision node: answer directly, call tool, or clarify."""

import json
import logging

from langchain_core.messages import HumanMessage, SystemMessage

from app.agents.chatbot.state import ChatState
from app.llm.factory import get_chat_model

logger = logging.getLogger(__name__)

SYSTEM_PROMPT = """Decide the next action based on intent and context.
Respond with JSON only:
{"action": "answer"|"tool"|"clarify", "tool_name": "<optional>", "tool_params": {}, "clarification": "<optional>"}

Available tools: search_products, create_order"""


CATALOG_PHRASES = (
    "what products",
    "what do you sell",
    "show products",
    "show me products",
    "list products",
    "product catalog",
    "your products",
    "do you have",
    "any products",
)


def product_search_query(message: str) -> str:
    """Use empty query for catalog-list questions; otherwise search by keywords."""
    lower = message.lower().strip()
    if any(phrase in lower for phrase in CATALOG_PHRASES):
        return ""
    return message.strip()


async def decide(state: ChatState) -> ChatState:
    intent = state.get("intent", "general_chat")
    context = state.get("retrieved_context", [])
    messages = state.get("messages", [])

    if intent == "create_order":
        return {
            **state,
            "pending_tool": {
                "tool_name": "create_order",
                "params": {"intent": intent},
            },
        }

    if intent == "product_search":
        last_user = next((m["content"] for m in reversed(messages) if m["role"] == "user"), "")
        return {
            **state,
            "pending_tool": {
                "tool_name": "search_products",
                "params": {"query": product_search_query(last_user)},
            },
        }

    model = get_chat_model()
    prompt = f"Intent: {intent}\nContext: {context}\nDecide action."
    try:
        response = await model.ainvoke([
            SystemMessage(content=SYSTEM_PROMPT),
            HumanMessage(content=prompt),
        ])
        parsed = json.loads(response.content)
        action = parsed.get("action", "answer")
        if action == "tool" and parsed.get("tool_name"):
            return {
                **state,
                "pending_tool": {
                    "tool_name": parsed["tool_name"],
                    "params": parsed.get("tool_params", {}),
                },
            }
    except Exception:
        logger.exception("Decision node failed, defaulting to answer")

    return {**state, "pending_tool": None}
