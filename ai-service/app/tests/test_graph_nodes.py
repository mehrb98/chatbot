"""Understand node tests."""

import json
from unittest.mock import AsyncMock, MagicMock, patch

import pytest

from app.agents.chatbot.nodes.understand import understand


@pytest.mark.asyncio
async def test_understand_defaults_on_empty_messages():
    state = {"messages": []}
    result = await understand(state)
    assert result["intent"] == "general_chat"


@pytest.mark.asyncio
async def test_understand_parses_intent():
    mock_response = MagicMock()
    mock_response.content = json.dumps({"intent": "product_search", "reason": "user wants products"})

    mock_model = AsyncMock()
    mock_model.ainvoke = AsyncMock(return_value=mock_response)

    with patch("app.agents.chatbot.nodes.understand.get_chat_model", return_value=mock_model):
        state = {"messages": [{"role": "user", "content": "find headphones"}]}
        result = await understand(state)

    assert result["intent"] == "product_search"
