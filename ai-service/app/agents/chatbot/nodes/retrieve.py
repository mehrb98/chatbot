"""RAG retrieval node."""

import logging

from app.agents.chatbot.state import ChatState
from app.rag.retriever import retrieve_documents

logger = logging.getLogger(__name__)


async def retrieve(state: ChatState) -> ChatState:
    intent = state.get("intent", "general_chat")
    if intent not in ("knowledge", "product_search"):
        return {**state, "retrieved_context": []}

    messages = state.get("messages", [])
    user_context = state.get("user_context", {})
    org_id = user_context.get("org_id")
    if not org_id:
        return {**state, "retrieved_context": []}

    last_user = next((m["content"] for m in reversed(messages) if m["role"] == "user"), "")
    if not last_user:
        return {**state, "retrieved_context": []}

    try:
        chunks = await retrieve_documents(org_id=org_id, query=last_user, limit=5)
    except Exception:
        logger.exception("RAG retrieval failed")
        chunks = []

    return {**state, "retrieved_context": chunks}
