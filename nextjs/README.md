# Next.js Frontend

Chat UI built with Next.js App Router and HeroUI v3.

## Setup

```bash
npm install
cp .env.example .env.local
npm run dev -- -p 3001
```

## Environment

| Variable | Description |
|---|---|
| NEXT_PUBLIC_API_URL | Rails API URL (default: http://localhost:3000) |

## Tests

```bash
npm run lint
npm run typecheck
npm test
```

## Components

- `components/chat/` — ChatWindow, MessageList, Message, MessageInput
- `components/sidebar/` — Compound Sidebar (Root/Section/Item)
- `hooks/useChat.ts` — SSE streaming hook

## Production

Build with `npm run build && npm start`. See [../docs/deployment.md](../docs/deployment.md).
