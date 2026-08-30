"""pgvector retriever with mandatory org scoping."""

import json
import logging
import uuid
from typing import Any

import asyncpg

from app.config.settings import settings
from app.rag.documents import chunk_text
from app.rag.embeddings import generate_embedding

logger = logging.getLogger(__name__)


async def _get_pool() -> asyncpg.Pool:
    return await asyncpg.create_pool(settings.rag_database_url, min_size=1, max_size=5)


async def ensure_schema() -> None:
    pool = await _get_pool()
    async with pool.acquire() as conn:
        await conn.execute("""
            CREATE SCHEMA IF NOT EXISTS ai_rag;
            CREATE TABLE IF NOT EXISTS ai_rag.document_chunks (
                id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                organization_id BIGINT NOT NULL,
                document_id UUID NOT NULL,
                content TEXT NOT NULL,
                embedding vector(1536),
                metadata JSONB DEFAULT '{}',
                created_at TIMESTAMPTZ DEFAULT NOW()
            );
            CREATE INDEX IF NOT EXISTS idx_document_chunks_org
                ON ai_rag.document_chunks (organization_id);
        """)
    await pool.close()


async def index_document(
    org_id: int,
    document_id: str,
    content: str,
    metadata: dict[str, Any] | None = None,
) -> int:
    chunks = chunk_text(content)
    pool = await _get_pool()
    count = 0
    async with pool.acquire() as conn:
        for chunk in chunks:
            embedding = await generate_embedding(chunk)
            embedding_str = "[" + ",".join(str(v) for v in embedding) + "]"
            await conn.execute(
                """
                INSERT INTO ai_rag.document_chunks
                    (id, organization_id, document_id, content, embedding, metadata)
                VALUES ($1, $2, $3, $4, $5::vector, $6::jsonb)
                """,
                uuid.uuid4(),
                org_id,
                uuid.UUID(document_id),
                chunk,
                embedding_str,
                json.dumps(metadata or {}),
            )
            count += 1
    await pool.close()
    return count


async def retrieve_documents(org_id: int, query: str, limit: int = 5) -> list[str]:
    embedding = await generate_embedding(query)
    embedding_str = "[" + ",".join(str(v) for v in embedding) + "]"

    pool = await _get_pool()
    async with pool.acquire() as conn:
        rows = await conn.fetch(
            """
            SELECT content
            FROM ai_rag.document_chunks
            WHERE organization_id = $1
            ORDER BY embedding <=> $2::vector
            LIMIT $3
            """,
            org_id,
            embedding_str,
            limit,
        )
    await pool.close()
    return [row["content"] for row in rows]
