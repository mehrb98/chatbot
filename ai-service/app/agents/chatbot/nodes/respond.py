"""Response generation node with streaming support."""

import logging
from typing import AsyncIterator

from langchain_core.messages import AIMessage, HumanMessage, SystemMessage

from app.agents.chatbot.state import ChatState
from app.llm.factory import get_chat_model

logger = logging.getLogger(__name__)

SYSTEM_PROMPT = """You are a helpful AI assistant for a business chatbot platform.
Use provided context and tool results when available. Be concise and accurate."""


async def generate_response(state: ChatState) -> str:
    messages = state.get("messages", [])
    context = state.get("retrieved_context", [])
    tool_results = state.get("tool_results", [])

    system_parts = [SYSTEM_PROMPT]
    if context:
        system_parts.append(f"Retrieved context:\n" + "\n".join(context))
    if tool_results:
        system_parts.append(f"Tool results:\n{tool_results}")

    lc_messages = [SystemMessage(content="\n\n".join(system_parts))]
    for msg in messages:
        if msg["role"] == "user":
            lc_messages.append(HumanMessage(content=msg["content"]))
        elif msg["role"] == "assistant":
            lc_messages.append(AIMessage(content=msg["content"]))

    model = get_chat_model()
    response = await model.ainvoke(lc_messages)
    return response.content


async def stream_response(state: ChatState) -> AsyncIterator[str]:
    messages = state.get("messages", [])
    context = state.get("retrieved_context", [])
    tool_results = state.get("tool_results", [])

    system_parts = [SYSTEM_PROMPT]
    if context:
        system_parts.append("Retrieved context:\n" + "\n".join(context))
    if tool_results:
        system_parts.append(f"Tool results:\n{tool_results}")

    lc_messages = [SystemMessage(content="\n\n".join(system_parts))]
    for msg in messages:
        if msg["role"] == "user":
            lc_messages.append(HumanMessage(content=msg["content"]))
        elif msg["role"] == "assistant":
            lc_messages.append(AIMessage(content=msg["content"]))

    model = get_chat_model()
    async for chunk in model.astream(lc_messages):
        if chunk.content:
            yield chunk.content
