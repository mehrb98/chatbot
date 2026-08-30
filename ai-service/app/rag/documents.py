"""Document chunking utilities."""

from app.config.settings import settings


def chunk_text(text: str, chunk_size: int | None = None, overlap: int | None = None) -> list[str]:
    size = chunk_size or settings.chunk_size
    
    overlap_size = overlap or settings.chunk_overlap
    
    if not text:
        return []

    chunks: list[str] = []
    start = 0
    
    while start < len(text):
        end = start + size
        chunks.append(text[start:end])
        start += size - overlap_size
        
    return chunks
