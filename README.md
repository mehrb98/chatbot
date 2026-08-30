# AI Chatbot Platform

Production-grade AI chatbot platform with three independent services:

- **nextjs/** — Next.js + HeroUI v3 frontend
- **rails-api/** — Rails API-only backend (auth, business logic, PostgreSQL)
- **ai-service/** — Python FastAPI + LangGraph AI service

## Architecture

```
Browser → Rails API → Python AI Service → LLM
              ↓              ↓
         PostgreSQL      ai_rag (pgvector)
              ↓
            Redis
```

AI never touches business Postgres schemas. All tool calls are re-authorized by Rails.

## Quick start

```bash
cp .env.example .env
docker compose up --build
```

Services:

| Service | URL |
|---|---|
| Next.js | http://localhost:3001 |
| Rails API | http://localhost:3000 |
| Swagger UI | http://localhost:3000/api-docs |
| AI Service | http://localhost:8000 |

Demo credentials (after seed): `demo@example.com` / `password123`

## Development (without Docker)

### Rails API

```bash
cd rails-api
bundle install
rails db:create db:migrate db:seed
rails server
```

### AI Service

```bash
cd ai-service
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

### Next.js

```bash
cd nextjs
npm install
npm run dev -- -p 3001
```

## Tests

```bash
# Rails
cd rails-api && bundle exec rspec

# AI Service
cd ai-service && pytest

# Next.js
cd nextjs && npm test
```

## Documentation

- [Deployment](docs/deployment.md)
- [PII Handling](docs/pii-handling.md)
