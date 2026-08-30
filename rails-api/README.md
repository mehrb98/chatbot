# Rails API

API-only Rails backend — authentication, authorization, conversations, orders, and AI orchestration.

## Setup

```bash
bundle install
cp .env.example .env
rails db:create db:migrate db:seed
rails server
```

## Environment

| Variable | Description |
|---|---|
| DATABASE_URL | PostgreSQL connection |
| REDIS_URL | Redis for Sidekiq and rate limiting |
| JWT_SECRET | User JWT signing secret |
| SERVICE_JWT_SECRET | AI service token secret |
| AI_SERVICE_URL | Python AI service URL |
| FRONTEND_URL | Next.js origin for CORS |
| USE_AI_SERVICE | `true` to use AI, `false` for echo bot |

## Tests

```bash
bundle exec rspec
bundle exec rubocop
```

## Key endpoints

- `POST /api/v1/auth/register` — create org + user
- `POST /api/v1/auth/login` — JWT in HttpOnly cookies
- `GET /api/v1/conversations` — list conversations (org-scoped)
- `POST /api/v1/conversations/:id/messages` — send message
- `GET /api/v1/conversations/:id/messages/stream` — SSE stream
- `POST /api/v1/internal/ai/tool_calls` — AI tool execution (service token)

## API documentation (Swagger)

Interactive OpenAPI docs are served at:

- **Swagger UI:** http://localhost:3000/api-docs
- **OpenAPI spec:** http://localhost:3000/api-docs/v1/swagger.yaml

The spec lives at [`swagger/v1/swagger.yaml`](swagger/v1/swagger.yaml).

## Production

See [../docs/deployment.md](../docs/deployment.md).
