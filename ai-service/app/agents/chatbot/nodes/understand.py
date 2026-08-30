"""Intent classification node."""

import json
import logging

from langchain_core.messages import HumanMessage, SystemMessage

from app.agents.chatbot.state import ChatState
from app.llm.factory import get_chat_model

logger = logging.getLogger(__name__)

SYSTEM_PROMPT = """Classify the user's intent into one of:
- general_chat: casual conversation or general questions
- knowledge: needs document/knowledge base lookup
- product_search: user wants to find products
- create_order: user wants to place an order
- clarify: need more information from user

Respond with JSON only: {"intent": "<one of above>", "reason": "<brief reason>"}"""


PRODUCT_SEARCH_PHRASES = (
    "what products",
    "what do you sell",
    "show products",
    "list products",
    "product catalog",
    "your products",
    "do you have",
    "any products",
    "find product",
    "search product",
    "looking for",
    "headphones",
    "watch",
    "hub",
)


def keyword_intent(message: str) -> str | None:
    lower = message.lower().strip()
    if any(phrase in lower for phrase in PRODUCT_SEARCH_PHRASES):
        return "product_search"
    if any(word in lower for word in ("order", "buy", "purchase")):
        return "create_order"
    return None


async def understand(state: ChatState) -> ChatState:
    messages = state.get("messages", [])
    last_user = next((m["content"] for m in reversed(messages) if m["role"] == "user"), "")

    if not last_user:
        return {**state, "intent": "general_chat"}

    keyword = keyword_intent(last_user)
    if keyword:
        return {**state, "intent": keyword}

    model = get_chat_model()
    try:
        response = await model.ainvoke([
            SystemMessage(content=SYSTEM_PROMPT),
            HumanMessage(content=last_user),
        ])
        parsed = json.loads(response.content)
        intent = parsed.get("intent", "general_chat")
    except Exception:
        logger.exception("Intent classification failed, defaulting to general_chat")
        intent = "general_chat"

    return {**state, "intent": intent}
