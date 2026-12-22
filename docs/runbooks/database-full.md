# Runbook: database full

Signal: `No space left on device` in the postgres or api log, writes fail with 500, or readiness fails. Both environments share the disk. Commands run on the host in `/opt/simpul`, with `C="infra/deploy/compose.sh prod"`.

**Never** run `docker system prune --volumes` or `docker volume prune`, never delete files inside the database volume (`pg_wal` included), and never delete rows from `journal_entries` or `postings`: they are append-only and balances depend on them.

1. See what fills the disk:

   ```bash
   df -h /var/lib/docker
   docker system df
   journalctl --disk-usage
   ```

2. Free space that is safe to free:

   ```bash
   docker image prune -f          # untagged old images; the running and last good api images are tagged and stay
   docker builder prune -f
   journalctl --vacuum-size=200M
   ```

   Container logs are already capped (5 files of 10 MB each). Staging can be stopped to protect production: `infra/deploy/compose.sh staging stop`.
3. Still full: grow the disk. Then `$C restart postgres api` and check `/api/v1/health/ready`.
4. If the database itself is large, find out why before anything else:

   ```bash
   $C exec postgres psql -U simpul -d simpul -c \
     "SELECT relname, pg_size_pretty(pg_total_relation_size(relid)) AS size
      FROM pg_stat_user_tables ORDER BY pg_total_relation_size(relid) DESC LIMIT 10"
   ```

   Expired tokens, codes, audit rows and demo users are purged by the api's own jobs; if those tables are big, look for `job failed` in the api log.
5. Run the [reconciliation check](reconciliation-drift.md), and take a backup: `$C exec backup backup.sh`.
