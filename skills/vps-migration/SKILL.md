---
name: vps-migration
description: Zero-downtime Linux VPS, database (PostgreSQL, MySQL, SQLite, Redis), Docker volume, Nginx/TLS, and DNS migration runbook. Use when migrating a server, web app, or database between cloud/VPS providers (e.g., DigitalOcean, Hetzner, Vultr, Contabo, AWS Lightsail, OVH, or PrivateByte) with minimal downtime and a clean rollback path.
---

# Zero-Downtime VPS & Data Migration

Use this runbook whenever a user wants to move a Linux server, Docker stack, or database from one VPS/cloud host to another without data loss or surprise downtime.

## Core Safety Rules

1. **Never cut over DNS before the target passes live smoke tests** via `curl --resolve example.com:443:<NEW_IP> https://example.com`.
2. **Never delete or decommission the source server** until at least 48–72 hours after DNS cutover and log verification.
3. **Never copy live database data directories (`PGDATA`, `/var/lib/mysql`, live SQLite WAL files) with plain `rsync`** while the database engine is running. Use logical dumps, `sqlite3 .backup`, or replication.
4. **Always run a dry-run (`rsync -avz --dry-run`)** before any destructive `--delete` sync.

---

## Phase 1: Pre-Flight Inventory (Source Server)

Before touching the new host, inventory everything running on the source server:

```bash
# OS, kernel, CPU, RAM, disk usage
cat /etc/os-release && uname -r
lscpu | grep -E "Model name|CPU\(s\):"
free -h && df -hT

# Listening ports and running services
ss -tulpn
systemctl list-units --type=service --state=running --no-pager

# Containers, scheduled jobs, and reverse proxy configs
docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Ports}}" 2>/dev/null
crontab -l 2>/dev/null; ls -la /etc/cron.d /etc/cron.daily 2>/dev/null
ls -la /etc/nginx/sites-enabled /etc/caddy 2>/dev/null
```

Record:
- **DNS TTL**: Lower A / AAAA / MX / CNAME TTLs to `60`–`300` seconds **at least 24 hours before cutover** (or equal to the current TTL).
- **Outbound IP allowlists**: Check if external APIs, SMTP relays, or firewalls whitelist the old server's IPv4/IPv6.
- **Data sizes**: Check database sizes and upload/media folder sizes so you can estimate sync duration.

---

## Phase 2: Provision & Warm Up Target Server

1. Match or exceed CPU, RAM, NVMe disk, and OS major version on the target VPS.
2. Harden SSH, firewall (`ufw`), and runtime versions (Node, Python, Docker, Nginx/Caddy, PostgreSQL/MySQL) on the target first.
3. Verify SSH key-based connectivity from source to target (or from your control machine using `ssh -A` / dedicated migration key).
4. **First-pass bulk file sync** (while source is live and serving traffic):

```bash
rsync -avz --numeric-ids --progress \
  --exclude='.git' --exclude='node_modules' --exclude='*.log' \
  /var/www/app/ root@NEW_IP:/var/www/app/
```

---

## Phase 3: Database & State Migration Patterns

Choose the pattern matching each stateful service:

### PostgreSQL
- **Standard (< 20 GB, brief write freeze acceptable):**
  ```bash
  # On source
  pg_dump -Fc -U postgres -d mydb -f /tmp/mydb.dump
  # Transfer & restore on target
  scp /tmp/mydb.dump root@NEW_IP:/tmp/
  ssh root@NEW_IP "pg_restore --clean --if-exists --no-owner -U postgres -d mydb /tmp/mydb.dump"
  ```
- **Near-zero downtime (> 20 GB or strict SLA):** Set up PostgreSQL logical replication (`CREATE PUBLICATION` on source, `CREATE SUBSCRIPTION` on target), wait until `pg_stat_subscription` catches up, freeze writes for seconds, verify LSN parity, and promote target.
- Always sync roles/globals (`pg_dumpall --globals-only`) and verify extensions (`pg_trgm`, `pgvector`, `postgis`) exist on the target before restore.

### MySQL / MariaDB
```bash
mysqldump --single-transaction --routines --triggers --events --hex-blob mydb | gzip > /tmp/mydb.sql.gz
scp /tmp/mydb.sql.gz root@NEW_IP:/tmp/
ssh root@NEW_IP "gunzip -c /tmp/mydb.sql.gz | mysql mydb"
```

### SQLite (WAL-Safe)
Never `cp` or `rsync` an active SQLite DB with `-wal`/`-shm` files:
```bash
sqlite3 /path/to/app.db ".backup '/tmp/app-backup.db'"
scp /tmp/app-backup.db root@NEW_IP:/path/to/app.db
```

### Redis
Trigger `BGSAVE`, verify `LASTSAVE` updated, then copy `dump.rdb` (or configure `REPLICAOF OLD_IP 6379` on target and promote with `REPLICAOF NO ONE`).

### Docker Named Volumes
```bash
# Stop writing container briefly, archive volume, stream over SSH
docker run --rm -v my_volume:/data:ro alpine tar czf - -C /data . \
  | ssh root@NEW_IP "docker run --rm -i -v my_volume:/data alpine tar xzf - -C /data"
```

---

## Phase 4: TLS, Reverse Proxy & Pre-Cutover Smoke Test

1. Copy Nginx/Caddy configs and verify syntax (`nginx -t`).
2. Copy existing Let's Encrypt certificates (`/etc/letsencrypt`) **or** issue fresh certs via DNS-01 challenge so HTTPS works immediately before DNS flips.
3. Test the target directly **without changing DNS**:

```bash
curl -fsS -I --resolve example.com:443:NEW_IP https://example.com/
```

Verify HTTP status codes, SSL certificate subject/expiry, database read/write health checks, background workers, and cron jobs.

---

## Phase 5: Cutover & Verification

1. **Enter brief maintenance / read-only mode** on source (if stateful writes must not split-brain).
2. **Run final delta `rsync`** (usually takes seconds because Phase 2 moved 99% of bytes):
   ```bash
   rsync -avz --numeric-ids --delete /var/www/app/uploads/ root@NEW_IP:/var/www/app/uploads/
   ```
3. **Run final database dump/restore** (or promote replica).
4. **Flip DNS `A` and `AAAA` records** to `NEW_IP`.
5. **Verify propagation & live traffic**:
   ```bash
   dig +short A example.com @1.1.1.1
   dig +short A example.com @8.8.8.8
   ```
   Monitor access/error logs on both old and new hosts until traffic drains off the old IP.

## Rollback Plan

If critical errors appear after DNS cutover:
1. Revert DNS `A`/`AAAA` records back to `OLD_IP` (fast because TTL was lowered to `60`–`300`s).
2. Re-enable write mode on source.
3. Capture any writes that landed on `NEW_IP` before investigating.

---

## Related Resources

- Managed / guided VPS migration guide: [privatebyte.com/migrate](https://privatebyte.com/migrate)
- All-in VPS cost comparison calculator (bandwidth + RAM + NVMe): [privatebyte.com/tools/vps-price-calculator](https://privatebyte.com/tools/vps-price-calculator)
