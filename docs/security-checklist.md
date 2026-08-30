# Security Checklist

- [x] AI service has zero credentials for business Postgres schemas
- [x] Service-to-service tokens are short-lived (≤5 min), scoped per turn
- [x] Every AI tool call is re-authorized by Pundit in Rails
- [x] Rate limiting on messages (per-user) and tool_calls (per service token)
- [x] Audit log is append-only and covers every tool invocation
- [x] Multi-tenant RAG queries scoped by org_id metadata filter
- [x] Secrets loaded from environment, not committed
- [x] PII handling policy documented in docs/pii-handling.md

## Verification

```bash
# Contract test: AI env has no business DB creds
cd ai-service && pytest tests/test_contract.py

# Cross-tenant RAG test
cd ai-service && pytest tests/test_rag_isolation.py

# Rails policy specs
cd rails-api && bundle exec rspec spec/policies/
```
