"""Embedding generation."""

import hashlib
import logging

from app.config.settings import settings

logger = logging.getLogger(__name__)


async def generate_embedding(text: str) -> list[float]:
    """Generate embedding vector. Uses deterministic hash-based fallback when no API key."""
    if settings.openai_api_key:
        try:
            from langchain_openai import OpenAIEmbeddings

            embeddings = OpenAIEmbeddings(
                model="text-embedding-3-small",
                api_key=settings.openai_api_key,
            )
            
            return await embeddings.aembed_query(text)
        except Exception:
            logger.exception("OpenAI embedding failed, using fallback")

    # Deterministic fallback for dev/test
    digest = hashlib.sha256(text.encode()).digest()
    dims = settings.embedding_dimensions
    
    return [((digest[i % len(digest)] / 255.0) * 2 - 1) for i in range(dims)]
