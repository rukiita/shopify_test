#!/usr/bin/env bash
# Creates a self-signed certificate for localhost in practice/certs (not committed).
# curl needs --cacert practice/certs/localhost.crt (or -k) to trust it.
set -euo pipefail

dir="$(cd "$(dirname "$0")/.." && pwd)/certs"
mkdir -p "$dir"

openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -keyout "$dir/localhost.key" \
  -out "$dir/localhost.crt" \
  -subj "/CN=localhost" \
  -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"

echo "Wrote $dir/localhost.crt and $dir/localhost.key"
