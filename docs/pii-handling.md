# PII Handling Policy

## Data sent to LLM providers

The following may be included in prompts sent to Anthropic/OpenAI:

- User message content from the current conversation turn
- Retrieved RAG chunks scoped to the user's organization
- Tool result summaries (product names, order IDs — never payment tokens)
- User role and entitlements (not email or password)

## Data kept in Rails only

- Passwords and password hashes
- JWT secrets and refresh tokens
- Payment provider references and card data
- Full audit logs with raw tool params
- Cross-organization data

## Redaction rules

1. Never include `password`, `password_digest`, or payment tokens in AI context
2. Audit logs store full params in Postgres; only summaries go to the LLM
3. RAG chunks must be org-scoped — cross-tenant retrieval is blocked at the retriever layer
4. Service tokens are short-lived (≤5 min) and never logged

## Retention

- Conversation messages: retained per org policy (default: indefinite)
- Audit logs: append-only, retained minimum 1 year
- LangGraph Redis state: TTL 1 hour per turn
