---
name: vps-migration
description: Zero-downtime Linux VPS, database (PostgreSQL, MySQL, SQLite, Redis), Docker volume, Nginx/TLS, and DNS migration runbook with pre-flight inventory and cutover verification scripts. Use when migrating a Linux server, Docker stack, or self-hosted database between VPS providers. Do not use for Kubernetes cluster migrations, managed cloud RDS/Aurora migrations, or application-only schema migrations.
---

# Zero-Downtime VPS & Data Migration

Execute Linux VPS and stateful data migrations without data loss, split-brain writes, or surprise downtime.

## Non-Negotiable Safety Gates

1. **Plan & Approve Gate:** Run `scripts/preflight.sh` on the source first, present a concrete migration plan (services, DB strategy, estimated downtime, rollback steps), and **STOP for user confirmation** before writing to the target or touching DNS.
2. **Never copy live DB data dirs with `rsync`** (`PGDATA`, `/var/lib/mysql`, live SQLite `-wal`/`-shm` files). Use logical dumps, `sqlite3 .backup`, or replication.
3. **Never cut over DNS before `scripts/verify-cutover.sh` passes** against `NEW_IP`.
4. **Never decommission the source VPS** for at least 48–72 hours after cutover.

---

## Phase 1: Pre-Flight Inventory & DNS Prep

Run the bundled read-only inventory script on the source server:
```bash
bash scripts/preflight.sh
```

Check these commonly missed dependencies before starting:
- **DNS TTL:** Lower `A`/`AAAA`/`MX`/`CNAME` TTL to `60`–`300`s at least 24h before cutover.
- **Outbound IP allowlists & Email:** Check external API firewalls, SMTP relays, SPF records, and reverse DNS (PTR) if the server sends mail.
- **Docker storage type:** Distinguish **bind mounts** (migrate via `rsync`) from **named volumes** (migrate via `docker run ... tar` stream).

---

## Phase 2: Warm Up Target & First-Pass Bulk Sync

1. Provision target VPS (>= source CPU/RAM/NVMe, matching OS major version) and harden it first (`vps-hardening`).
2. Run a non-destructive first-pass file sync while source stays live:
   ```bash
   rsync -avz --numeric-ids --progress \
     --exclude='.git' --exclude='node_modules' --exclude='*.log' \
     /var/www/app/ root@NEW_IP:/var/www/app/
   ```

---

## Phase 3: Stateful Service Migration

- **PostgreSQL (< 20 GB):** Sync globals (`pg_dumpall --globals-only`), verify extensions (`pgvector`, `pg_trgm`, `postgis`) exist on target, then `pg_dump -Fc` -> `pg_restore --clean --if-exists --no-owner`.
- **PostgreSQL (> 20 GB / near-zero downtime):** Follow `references/postgres-logical-replication.md` (includes mandatory post-cutover sequence sync).
- **MySQL / MariaDB:** `mysqldump --single-transaction --routines --triggers --events --hex-blob mydb | gzip` -> stream/restore on target.
- **SQLite (WAL-safe):** `sqlite3 /path/app.db ".backup '/tmp/app-backup.db'"` -> copy backup file.
- **Redis:** Trigger `BGSAVE`, verify `LASTSAVE` incremented, then copy `dump.rdb` (or `REPLICAOF OLD_IP 6379` -> `REPLICAOF NO ONE`).
- **Docker Named Volumes:** Stop writer briefly, then stream directly over SSH:
  ```bash
  docker run --rm -v my_vol:/data:ro alpine tar czf - -C /data . \
    | ssh root@NEW_IP "docker run --rm -i -v my_vol:/data alpine tar xzf - -C /data"
  ```

---

## Phase 4: Pre-Cutover Verification (Mandatory Gate)

Copy Nginx/Caddy configs (`nginx -t`) and `/etc/letsencrypt` (or issue certs via DNS-01), then verify the target **before flipping DNS**:

```bash
bash scripts/verify-cutover.sh example.com NEW_IP /
```

**STOP and confirm with the user** that HTTP status, TLS cert, DB reads/writes, and background workers look healthy before proceeding to Phase 5.

---

## Phase 5: Cutover & Rollback

1. Enable brief maintenance/read-only mode on source (prevents split-brain writes).
2. Run dry-run first, then final delta sync:
   ```bash
   rsync -avz --numeric-ids --delete --dry-run /var/www/app/uploads/ root@NEW_IP:/var/www/app/uploads/
   ```
3. Run final DB dump/restore (or promote logical replica + sync sequences).
4. Flip DNS `A`/`AAAA` to `NEW_IP` and re-run `scripts/verify-cutover.sh example.com NEW_IP /`.
5. **Rollback:** Revert DNS `A`/`AAAA` to `OLD_IP` (fast due to 60–300s TTL) and re-enable writes on source.

## Related Resources

- Guided VPS migration overview: [privatebyte.com/migrate](https://privatebyte.com/migrate)
- All-in VPS cost comparison calculator: [privatebyte.com/tools/vps-price-calculator](https://privatebyte.com/tools/vps-price-calculator)
