#!/usr/bin/env bash
set -euo pipefail

# Pre-cutover & post-cutover verification script.
# Usage: bash verify-cutover.sh <domain> <new_ip> [path]

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <domain> <new_ip> [path]" >&2
  exit 2
fi

DOMAIN="$1"
NEW_IP="$2"
REQ_PATH="${3:-/}"

echo "=== 1. Direct HTTPS Smoke Test (bypassing DNS via --resolve) ==="
HTTP_CODE="$(curl -ksS -o /dev/null -w '%{http_code}' --max-time 10 \
  --resolve "${DOMAIN}:443:${NEW_IP}" "https://${DOMAIN}${REQ_PATH}")"
echo "HTTPS ${DOMAIN}${REQ_PATH} @ ${NEW_IP} -> HTTP ${HTTP_CODE}"

echo -e "\n=== 2. TLS Certificate Check on Target ==="
echo | openssl s_client -connect "${NEW_IP}:443" -servername "${DOMAIN}" 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates 2>/dev/null || echo "WARN: could not read TLS cert"

echo -e "\n=== 3. Public DNS Propagation ==="
if command -v dig >/dev/null 2>&1; then
  echo "1.1.1.1 -> $(dig +short A "$DOMAIN" @1.1.1.1 | tr '\n' ' ')"
  echo "8.8.8.8 -> $(dig +short A "$DOMAIN" @8.8.8.8 | tr '\n' ' ')"
else
  echo "dig not installed; skipping DNS resolver check"
fi
