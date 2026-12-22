#!/bin/sh
# Runs inside the postgres container started by backup_test.sh.
set -eu
export PATH="/stubs:$PATH"

fail() { echo "FAIL: $*" >&2; exit 1; }
count() { find "/remote/$1" -type f | wc -l | tr -d ' '; }

echo stub-identity >/tmp/age.key

mkdir -p /remote/daily /remote/weekly
for i in $(seq 10 23); do : >"/remote/daily/simpul-200001${i}T000000Z.dump.age"; done
for i in $(seq 10 17); do : >"/remote/weekly/simpul-2000-W$i.dump.age"; done

sh /backup/backup.sh >/dev/null || fail "backup"
[ "$(count daily)" = 14 ] || fail "daily = $(count daily), want 14"
[ "$(count weekly)" = 8 ] || fail "weekly = $(count weekly), want 8"
[ ! -e /remote/daily/simpul-20000110T000000Z.dump.age ] || fail "oldest daily kept"
[ -e /remote/daily/simpul-20000111T000000Z.dump.age ] || fail "second oldest daily pruned"
[ ! -e /remote/weekly/simpul-2000-W10.dump.age ] || fail "oldest weekly kept"

# The week's first backup stays: a later, damaged database must not overwrite it.
week="/remote/weekly/simpul-$(date -u +%G-W%V).dump.age"
[ -s "$week" ] || fail "no weekly backup for this week"
echo first-of-week >"$week"
sleep 1
sh /backup/backup.sh >/dev/null || fail "second backup"
[ "$(cat "$week")" = first-of-week ] || fail "weekly overwritten"

before="$(cd /remote/daily && sha256sum ./*)"
PGPASSWORD=wrong sh /backup/backup.sh >/dev/null 2>&1 && fail "backup succeeded with a failing pg_dump"
[ "$(cd /remote/daily && sha256sum ./*)" = "$before" ] || fail "a failed dump changed daily/"

out="$(sh /backup/restore-drill.sh /tmp/age.key 2>&1)" || fail "drill: $out"
case "$out" in *"users=1 "*) ;; *) fail "drill output: $out" ;; esac
[ "$(psql -tAc 'SELECT count(*) FROM users')" = 1 ] || fail "drill touched the live database"

sh /backup/restore-drill.sh /tmp/nope.key >/dev/null 2>&1 && fail "drill passed without the identity"

# The dumps are not signed: whoever can write to the bucket can craft one. The drill restores it as an ordinary
# role, so code in it cannot run a program or read the key file.
psql -v ON_ERROR_STOP=1 -q <<'SQL'
CREATE FUNCTION public.probe(int) RETURNS boolean LANGUAGE plpgsql AS
  $$ BEGIN COPY (SELECT 1) TO PROGRAM 'touch /tmp/pwned'; RETURN true; END $$;
CREATE TABLE public.crafted (x int CHECK (public.probe(x)));
INSERT INTO public.crafted VALUES (1);
SQL
sleep 1
sh /backup/backup.sh >/dev/null || fail "backup of crafted data"
out="$(sh /backup/restore-drill.sh /tmp/age.key 2>&1)" && fail "drill restored a crafted dump: $out"
[ ! -e /tmp/pwned ] || fail "the crafted dump ran a program during the drill"
psql -qc "DROP TABLE public.crafted" -c "DROP FUNCTION public.probe(int)"

# Overlapping runs (the cron job and a manual one) take turns.
STUB_SLOW=1 sh /backup/backup.sh >/dev/null &
first=$!
STUB_SLOW=1 sh /backup/backup.sh >/dev/null || fail "second of two overlapping backups"
wait "$first" || fail "first of two overlapping backups"
[ ! -e /tmp/overlap ] || fail "two backups ran at the same time"
sleep 1

# A backup whose balance disagrees with its postings must fail the drill (INV-1).
psql -qc "INSERT INTO accounts (user_id, name, type, institution_name, currency, is_budgeted, balance_minor)
  SELECT id, 'Drift', 'CASH', 'Cash', 'IDR', false, 5 FROM users"
sleep 1
sh /backup/backup.sh >/dev/null || fail "backup of drifted data"
out="$(sh /backup/restore-drill.sh /tmp/age.key 2>&1)" && fail "drill passed on drifted balances"
case "$out" in *"drift=1"*) ;; *) fail "drift not reported: $out" ;; esac

# A backup without a single user: a warning on staging, a failure on prod (an empty or wrong database).
psql -qc "DELETE FROM users"
sleep 1
sh /backup/backup.sh >/dev/null || fail "backup of an empty database"
out="$(APP_ENV=staging sh /backup/restore-drill.sh /tmp/age.key 2>&1)" || fail "drill on empty staging: $out"
case "$out" in *"WARN: users=0"*) ;; *) fail "no warning for users=0: $out" ;; esac
out="$(APP_ENV=prod sh /backup/restore-drill.sh /tmp/age.key 2>&1)" && fail "drill passed an empty prod backup"
case "$out" in *FAIL*"users=0"*) ;; *) fail "users=0 not reported: $out" ;; esac

# Stale backups mean the job stopped: the drill must say so.
find /remote/daily -type f -exec touch -d '2000-01-01 00:00:00' {} +
out="$(sh /backup/restore-drill.sh /tmp/age.key 2>&1)" && fail "drill passed with no recent backup"
case "$out" in *"48h"*) ;; *) fail "stale message: $out" ;; esac
exit 0
