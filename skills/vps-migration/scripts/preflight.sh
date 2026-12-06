#!/usr/bin/env bash
set -euo pipefail

# Read-only source VPS pre-flight inventory for migration planning.
# Safe to run on production hosts; makes zero modifications.

echo "=== HOST & OS ==="
hostname -f 2>/dev/null || hostname
grep -E '^(PRETTY_NAME|VERSION_ID)=' /etc/os-release 2>/dev/null || uname -a
uname -r

echo -e "\n=== CPU / RAM / DISK ==="
nproc 2>/dev/null | xargs -I{} echo "vCPUs: {}"
free -h 2>/dev/null || true
df -hT --exclude-type=tmpfs --exclude-type=devtmpfs 2>/dev/null || df -h

echo -e "\n=== LISTENING PORTS ==="
ss -tulpn 2>/dev/null || netstat -tulpn 2>/dev/null || true

echo -e "\n=== RUNNING SYSTEMD SERVICES (NON-SYSTEM) ==="
systemctl list-units --type=service --state=running --no-pager --plain 2>/dev/null \
  | grep -Ev '^(systemd-|dbus|getty|user@|polkit|snapd|cron|rsyslog|udev)' | head -n 40 || true

echo -e "\n=== DOCKER CONTAINERS & VOLUMES ==="
if command -v docker >/dev/null 2>&1; then
  docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Ports}}" 2>/dev/null || true
  echo "--- Volumes ---"
  docker volume ls -q 2>/dev/null || true
else
  echo "Docker not installed"
fi

echo -e "\n=== DATABASES DETECTED ==="
for bin in psql mysql mariadb mongod redis-server sqlite3; do
  if command -v "$bin" >/dev/null 2>&1; then
    echo "found: $bin ($("$bin" --version 2>/dev/null | head -n1))"
  fi
done

echo -e "\n=== REVERSE PROXIES & TLS ==="
ls -1 /etc/nginx/sites-enabled 2>/dev/null | sed 's/^/nginx: /' || true
[[ -f /etc/caddy/Caddyfile ]] && echo "caddy: /etc/caddy/Caddyfile present"
[[ -d /etc/letsencrypt/live ]] && ls -1 /etc/letsencrypt/live 2>/dev/null | sed 's/^/letsencrypt: /' || true

echo -e "\n=== CRON & SYSTEMD TIMERS ==="
crontab -l 2>/dev/null | grep -v '^#' | grep -v '^$' || true
ls -1 /etc/cron.d 2>/dev/null | sed 's/^/cron.d: /' || true
systemctl list-timers --all --no-pager --plain 2>/dev/null | head -n 15 || true
