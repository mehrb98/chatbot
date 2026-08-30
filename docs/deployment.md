# Deployment Guide

## Production stack

- **Frontend:** Next.js behind Cloudflare CDN
- **API:** Rails API-only behind Cloudflare or nginx reverse proxy
- **AI:** Python FastAPI (internal network only, not public)
- **Database:** PostgreSQL 16 with pgvector
- **Cache/Queues:** Redis 7

## Quick start (self-hosted)

```bash
cp .env.example .env
# Edit secrets: JWT_SECRET, SERVICE_JWT_SECRET, ANTHROPIC_API_KEY

docker compose -f docker-compose.prod.yml up -d
```

## Cloudflare setup

1. Point DNS A record to your origin server
2. Enable TLS (Full Strict) with origin certificate
3. Cache rules: cache `/_next/static/*`, bypass `/api/*`
4. WAF: rate-limit `/api/v1/conversations/*/messages`

## nginx (self-hosted alternative)

```nginx
server {
  listen 443 ssl;
  server_name app.example.com;

  location /api/ {
    proxy_pass http://rails-api:3000;
    proxy_set_header Host $host;
    proxy_buffering off;  # required for SSE
  }

  location / {
    proxy_pass http://nextjs:3001;
  }
}
```

## Managed Postgres migration

1. Provision PostgreSQL 16 with pgvector extension
2. Run `docker/postgres/init.sql` on managed instance
3. Update `DATABASE_URL` and `RAG_DATABASE_URL` in production env
4. Run `rails db:migrate` against new database
5. Verify AI service connects with `ai_service` role only

## Managed Redis migration

1. Provision Redis 7 (ElastiCache, Upstash, etc.)
2. Update `REDIS_URL` in all services
3. Sidekiq and RQ workers use the same Redis instance (different DB indexes)

## Secret management

Store in AWS SSM, Doppler, or similar:

- `JWT_SECRET`, `SERVICE_JWT_SECRET`
- `ANTHROPIC_API_KEY`, `OPENAI_API_KEY`
- `POSTGRES_PASSWORD`, `AI_SERVICE_DB_PASSWORD`

Never commit secrets to the repository.

## Production checklist

- [ ] CORS locked to production domain
- [ ] Cookies: `Secure`, `HttpOnly`, `SameSite=Lax`
- [ ] AI service not exposed publicly
- [ ] Database backups enabled
- [ ] Sidekiq/RQ workers running
- [ ] Health checks passing
