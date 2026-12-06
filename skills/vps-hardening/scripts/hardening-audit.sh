#!/usr/bin/env bash
set -euo pipefail

# Read-only Linux VPS hardening posture audit (Ubuntu/Debian).
# Detects SSH config risks, Ubuntu 24.04 ssh.socket gotcha, UFW status,
# Docker-bypassing-UFW exposure, fail2ban, and unattended-upgrades.

echo "=== 1. OS & SSH Effective Config ==="
grep -E '^PRETTY_NAME=' /etc/os-release 2>/dev/null || uname -a
if command -v sshd >/dev/null 2>&1; then
  sshd -T 2>/dev/null | grep -E '^(port|permitrootlogin|passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|maxauthtries) ' || echo "WARN: run with sudo to inspect sshd -T"
fi

echo -e "\n=== 2. Ubuntu 24.04+ ssh.socket Check ==="
if systemctl is-active ssh.socket >/dev/null 2>&1; then
  echo "ACTIVE: ssh.socket (NOTE: changing Port in sshd_config alone is ignored; override ssh.socket!)"
  systemctl show ssh.socket -p Listen 2>/dev/null || true
else
  echo "ssh.socket not active (standard ssh.service)"
fi

echo -e "\n=== 3. Firewall (UFW) & Docker Bypass Check ==="
if command -v ufw >/dev/null 2>&1; then
  ufw status 2>/dev/null | head -n 20 || echo "WARN: run with sudo for ufw status"
else
  echo "WARN: ufw not installed"
fi

if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  EXPOSED="$(docker ps --format '{{.Names}}: {{.Ports}}' | grep -E '0\.0\.0\.0:|:::' || true)"
  if [[ -n "$EXPOSED" ]]; then
    echo "WARN: Docker containers bound to 0.0.0.0/::: bypass UFW by default:"
    echo "$EXPOSED"
  else
    echo "OK: no Docker containers published on 0.0.0.0"
  fi
fi

echo -e "\n=== 4. Fail2ban & Unattended Upgrades ==="
systemctl is-active fail2ban 2>/dev/null | sed 's/^/fail2ban: /' || echo "fail2ban: inactive"
systemctl is-active unattended-upgrades 2>/dev/null | sed 's/^/unattended-upgrades: /' || echo "unattended-upgrades: inactive"
