# PostgreSQL Zero-Downtime Logical Replication Reference

Use this when migrating a PostgreSQL database > 20 GB or when a multi-minute `pg_dump`/`pg_restore` freeze is unacceptable.

## Requirements
- Source and target PostgreSQL >= 10 (target major version >= source major version).
- Every replicated table should have a `PRIMARY KEY` (or `REPLICA IDENTITY FULL`).
- Logical replication does **not** replicate DDL (`ALTER TABLE`) or sequences automatically — freeze schema changes during migration and sync sequences at cutover.

## 1. Source Configuration (`postgresql.conf` & `pg_hba.conf`)
```ini
# postgresql.conf (requires restart)
wal_level = logical
max_replication_slots = 4
max_wal_senders = 4
```
```
# pg_hba.conf (reload)
host replication replicator <TARGET_IP>/32 scram-sha-256
```

Create replication user and publication on source:
```sql
CREATE ROLE replicator WITH REPLICATION LOGIN PASSWORD '<strong-password>';
GRANT USAGE ON SCHEMA public TO replicator;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO replicator;
CREATE PUBLICATION migration_pub FOR ALL TABLES;
```

## 2. Copy Roles & Schema Only to Target
```bash
pg_dumpall --globals-only -U postgres > /tmp/globals.sql
pg_dump --schema-only -U postgres -d mydb > /tmp/schema.sql
# Transfer and apply on target before creating subscription:
psql -U postgres -f /tmp/globals.sql
psql -U postgres -d mydb -f /tmp/schema.sql
```

## 3. Create Subscription on Target
```sql
CREATE SUBSCRIPTION migration_sub
  CONNECTION 'host=<SOURCE_IP> port=5432 dbname=mydb user=replicator password=<strong-password> sslmode=require'
  PUBLICATION migration_pub;
```

Monitor catch-up until `pg_stat_subscription` shows active streaming and `received_lsn = latest_end_lsn`.

## 4. Cutover (Seconds of Downtime)
1. Stop app writes on source.
2. Verify `pg_current_wal_lsn()` on source equals `latest_end_lsn` on target.
3. **Sync sequences on target** (logical replication does not advance `SERIAL`/`IDENTITY` sequences):
   ```sql
   -- Run on source to generate setval statements, then apply on target:
   SELECT format('SELECT setval(%L, %s, true);', schemaname || '.' || sequencename, COALESCE(last_value, 1))
   FROM pg_sequences WHERE schemaname = 'public';
   ```
4. Drop subscription on target (`DROP SUBSCRIPTION migration_sub;`), point app/DNS to target, and resume writes.
