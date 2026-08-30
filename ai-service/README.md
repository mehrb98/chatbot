# AI Service

Python FastAPI service with LangGraph orchestration, RAG, and tool dispatch to Rails.

## Setup

```bash
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload --port 8000
```

## Environment

| Variable | Description |
|---|---|
| RAG_DATABASE_URL | Postgres connection (ai_rag schema only) |
| REDIS_URL | LangGraph state checkpointing |
| RAILS_API_URL | Rails API for tool calls |
| LLM_PROVIDER | `ollama` (free/local), `anthropic`, or `openai` |
| OLLAMA_BASE_URL | Ollama server URL (default: `http://host.docker.internal:11434`) |
| OLLAMA_MODEL | Ollama model name (default: `llama3.2`) |
| ANTHROPIC_API_KEY | Anthropic API key (if using `anthropic`) |
| OPENAI_API_KEY | OpenAI API key (if using `openai`) |

## LLM without a paid API key

### Option 1 — Ollama (free, local, real AI)

1. Install [Ollama](https://ollama.com) and pull a model:
   ```bash
   ollama pull llama3.2
   ```
2. In root `.env`:
   ```bash
   LLM_PROVIDER=ollama
   OLLAMA_MODEL=llama3.2
   ```
3. Restart: `docker compose up -d --build ai-service rails-api`

### Option 2 — Echo mode (no LLM at all)

Leave all API keys empty and set in root `.env`:
```bash
USE_AI_SERVICE=false
```
Rails will echo your message back — good for testing auth, UI, and SSE streaming.

## Tests

```bash
pytest
ruff check .
```

## Endpoints

- `GET /health`
- `POST /agents/chatbot/run` — SSE stream for AI turn
- `POST /rag/index` — chunk + embed documents
- `POST /rag/query` — similarity search (org-scoped)

## Security

This service has **no credentials** for business Postgres schemas. All mutations go through Rails `/api/v1/internal/ai/tool_calls`.
