#!/usr/bin/env bash
set -euo pipefail

# Read-only CGNAT detector: compares local interface IPs, RFC 6598 (100.64.0.0/10)
# traceroute hops, and public IPv4 seen externally. Emits JSON or human summary.

JSON_MODE=0
[[ "${1:-}" == "--json" ]] && JSON_MODE=1

PUBLIC_IP="$(curl -4 -fsS --max-time 6 https://ifconfig.me 2>/dev/null || echo "unknown")"

if command -v ip >/dev/null 2>&1; then
  LOCAL_IPS="$(ip -4 -o addr show scope global 2>/dev/null | awk '{print $4}' | cut -d/ -f1 | tr '\n' ',' | sed 's/,$//')"
else
  LOCAL_IPS="$(ifconfig 2>/dev/null | awk '/inet / && $2 != "127.0.0.1" {print $2}' | tr '\n' ',' | sed 's/,$//')"
fi

HOP_LINE=""
if command -v traceroute >/dev/null 2>&1; then
  HOP_LINE="$(traceroute -n -m 4 -w 2 1.1.1.1 2>/dev/null | grep -Eo '100\.(6[4-9]|[7-9][0-9]|1[0-1][0-9]|12[0-7])\.[0-9]+\.[0-9]+' | head -n1 || true)"
elif command -v tracepath >/dev/null 2>&1; then
  HOP_LINE="$(tracepath -n -m 4 1.1.1.1 2>/dev/null | grep -Eo '100\.(6[4-9]|[7-9][0-9]|1[0-1][0-9]|12[0-7])\.[0-9]+\.[0-9]+' | head -n1 || true)"
fi

CGNAT_LIKELY="false"
REASON="no RFC 6598 (100.64.0.0/10) hop detected in first 4 hops; verify router WAN IP matches public_ip"
if [[ -n "$HOP_LINE" ]]; then
  CGNAT_LIKELY="true"
  REASON="RFC 6598 CGNAT hop detected ($HOP_LINE)"
elif [[ "$PUBLIC_IP" != "unknown" && "$LOCAL_IPS" == *"$PUBLIC_IP"* ]]; then
  CGNAT_LIKELY="false"
  REASON="host interface directly holds public IPv4 ($PUBLIC_IP)"
fi

if [[ "$JSON_MODE" -eq 1 ]]; then
  printf '{"public_ip":"%s","local_ips":"%s","rfc6598_hop":"%s","cgnat_likely":%s,"reason":"%s"}\n' \
    "$PUBLIC_IP" "$LOCAL_IPS" "$HOP_LINE" "$CGNAT_LIKELY" "$REASON"
else
  echo "Public IPv4  : $PUBLIC_IP"
  echo "Local IPv4s  : ${LOCAL_IPS:-none}"
  echo "RFC6598 Hop  : ${HOP_LINE:-none}"
  echo "CGNAT Likely : $CGNAT_LIKELY"
  echo "Note         : $REASON"
fi
