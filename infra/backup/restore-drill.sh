#!/bin/sh
# Restore a backup into a throwaway PostgreSQL inside this container and check it. The live database is never touched.
# APP_ENV=prod also fails a backup with no users.
# usage: restore-drill.sh <age identity file> [daily/<name> | weekly/<name>]   (default: newest daily, max 48h old)
# shellcheck disable=SC3040 # busybox ash has pipefail
set -euo pipefail
identity="${1:?usage: restore-drill.sh <age identity file> [object]}"
: "${BACKUP_REMOTE:?}"

object="${2:-}"
if [ -z "$object" ]; then
  name="$(rclone lsf "$BACKUP_REMOTE/daily" --files-only --max-age 48h | sort | tail -n 1)"
  [ -n "$name" ] || { echo "FAIL: no backup newer than 48h in daily/" >&2; exit 1; }
  object="daily/$name"
fi

work="$(mktemp -d)"
trap 'su postgres -c "pg_ctl -D $work/pg -m immediate stop" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT

rclone copyto "$BACKUP_REMOTE/$object" "$work/db.age"
age -d -i "$identity" -o "$work/db.dump" "$work/db.age"
chown -R postgres "$work"

# From here on everything talks to the throwaway server's socket, not the server the PG* variables name.
unset PGHOST PGPORT PGUSER PGPASSWORD PGDATABASE
export PGHOST="$work" PGUSER=postgres
# The dumps are not signed, so a crafted one must find no superuser: it is restored and queried as an ordinary role.
su postgres -c "initdb -D $work/pg -U postgres --auth=trust --encoding=UTF8 --no-locale >/dev/null &&
  pg_ctl -D $work/pg -w -l $work/log -o \"-c listen_addresses='' -k $work\" start >/dev/null &&
  createuser restorer && createdb -O restorer drill &&
  pg_restore -U restorer --exit-on-error --no-owner --no-privileges -d drill $work/db.dump"

# Schema version, row counts and INV-1 (spec 8.4: every balance equals the sum of its postings).
result="$(psql -U restorer -v ON_ERROR_STOP=1 -d drill -tAc "SELECT
  (SELECT coalesce(max(version_id), 0) FROM goose_db_version),
  (SELECT count(*) FROM users),
  (SELECT count(*) FROM journal_entries),
  (SELECT count(*) FROM (SELECT a.id FROM accounts a LEFT JOIN postings p ON p.account_id = a.id
     GROUP BY a.id, a.balance_minor HAVING a.balance_minor <> coalesce(sum(p.amount_minor), 0)) d)")"
IFS='|' read -r schema users journals drift <<EOF
$result
EOF

summary="$object schema=$schema users=$users journals=$journals drift=$drift"
# No users is not a usable production backup: an empty or wrong database was dumped.
if [ "$schema" -eq 0 ] || [ "$drift" -ne 0 ] || { [ "$users" -eq 0 ] && [ "${APP_ENV:-}" = prod ]; }; then
  echo "FAIL: $summary" >&2
  exit 1
fi
[ "$users" -ne 0 ] || echo "WARN: users=0, the backup holds no accounts" >&2
echo "PASS: $summary"
