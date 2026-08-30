#!/usr/bin/env bash
# Simple SSE load test using curl
# Usage: ./scripts/load-test-sse.sh <conversation_id> <auth_cookie>

CONVERSATION_ID=${1:-1}
API_URL=${API_URL:-http://localhost:3000}
REQUESTS=${REQUESTS:-10}

echo "Load testing SSE endpoint with $REQUESTS concurrent requests..."

for i in $(seq 1 $REQUESTS); do
  curl -s -N -H "Accept: text/event-stream" \
    "$API_URL/api/v1/conversations/$CONVERSATION_ID/messages/stream" &
done

wait
echo "Done."
