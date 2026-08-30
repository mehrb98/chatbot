"""RAG indexing and query endpoints."""

import logging
import uuid

from fastapi import APIRouter
from pydantic import BaseModel

from app.rag.retriever import ensure_schema, index_document, retrieve_documents

logger = logging.getLogger(__name__)
router = APIRouter(tags=["rag"])


class IndexRequest(BaseModel):
    org_id: int
    document_id: str | None = None
    content: str
    metadata: dict | None = None


class QueryRequest(BaseModel):
    org_id: int
    query: str
    limit: int = 5


@router.post("/index")
async def index(request: IndexRequest) -> dict:
    await ensure_schema()
    doc_id = request.document_id or str(uuid.uuid4())
    count = await index_document(
        org_id=request.org_id,
        document_id=doc_id,
        content=request.content,
        metadata=request.metadata,
    )
    return {"data": {"document_id": doc_id, "chunks_indexed": count}}


@router.post("/query")
async def query(request: QueryRequest) -> dict:
    chunks = await retrieve_documents(
        org_id=request.org_id,
        query=request.query,
        limit=request.limit,
    )
    return {"data": {"chunks": chunks}}
