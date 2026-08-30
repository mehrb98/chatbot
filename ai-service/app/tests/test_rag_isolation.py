"""Cross-tenant RAG isolation tests."""

from unittest.mock import AsyncMock, patch

import pytest

from app.rag.retriever import retrieve_documents


@pytest.mark.asyncio
async def test_retriever_query_scopes_by_organization_id():
    captured: dict = {}

    class FakeConn:
        async def fetch(self, query, org_id, embedding, limit):
            captured["query"] = query
            captured["org_id"] = org_id
            return []

    class FakePool:
        def acquire(self):
            return self

        async def __aenter__(self):
            return FakeConn()

        async def __aexit__(self, *args):
            pass

        async def close(self):
            pass

    with patch("app.rag.retriever._get_pool", AsyncMock(return_value=FakePool())):
        with patch("app.rag.retriever.generate_embedding", AsyncMock(return_value=[0.1, 0.2])):
            await retrieve_documents(org_id=42, query="test query", limit=3)

    assert "organization_id = $1" in captured["query"]
    assert captured["org_id"] == 42
