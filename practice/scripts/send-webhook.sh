#!/usr/bin/env bash
# Sends a signed orders/create webhook, the way Shopify signs a delivery:
# base64(HMAC-SHA256(secret, raw body)) in X-Shopify-Hmac-Sha256.
#
#   URL=...     target (default: https://localhost:8443/webhooks/orders)
#   BODY=...    payload file (default: practice/fixtures/orders-create.json)
#   TAMPER=1    change the body after signing; the app should answer 401
#   VERBOSE=1   show the whole exchange (curl -v)
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
url="${URL:-https://localhost:8443/webhooks/orders}"
body_file="${BODY:-$root/fixtures/orders-create.json}"
secret="$(grep '^SHOPIFY_API_SECRET=' "$root/app.env" | cut -d= -f2-)"

body="$(cat "$body_file")"
hmac="$(printf '%s' "$body" | openssl dgst -sha256 -hmac "$secret" -binary | base64)"

if [ "${TAMPER:-}" = "1" ]; then
  body="${body} "
fi

curl_opts=(-sS -i)
[ "${VERBOSE:-}" = "1" ] && curl_opts=(-sS -v)
[ -f "$root/certs/localhost.crt" ] && curl_opts+=(--cacert "$root/certs/localhost.crt")

curl "${curl_opts[@]}" -X POST "$url" \
  -H "Content-Type: application/json" \
  -H "X-Shopify-Topic: orders/create" \
  -H "X-Shopify-Shop-Domain: practice-store.myshopify.com" \
  -H "X-Shopify-API-Version: 2026-10" \
  -H "X-Shopify-Webhook-Id: practice-$(date +%s)-$RANDOM" \
  -H "X-Shopify-Event-Id: practice-event-$RANDOM" \
  -H "X-Shopify-Triggered-At: $(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  -H "X-Shopify-Hmac-Sha256: $hmac" \
  --data-binary "$body"
echo
