#!/usr/bin/env bash
# EXPLAIN (ANALYZE, BUFFERS) of the generated ListJournals for a Wallet filter, page size 20:
# page 1, and a middle page (cursor = the row at offset 6000 of the order). Issue #23.
# Usage: perf/explain.sh [container] [database]   (defaults: simpul-dev-postgres-1, simpul_perf)
set -euo pipefail
C=${1:-simpul-dev-postgres-1}; DB=${2:-simpul_perf}
cd "$(dirname "$0")/.."
SQL=$(awk '/^const listJournals = `/{f=1; sub(/^const listJournals = `/,"")} f{ if ($0 ~ /`$/) {sub(/`$/,""); print; exit} print }' internal/store/ledger.sql.go | grep -v '^-- name')
UID_='00000000-0000-4000-8000-000000000001'; ACC='00000000-0000-4000-8000-0000000000a0'
# EXECUTE argument list in the order sqlc passes them (it changes when the query changes).
args() { # $1 account  $2 cursor on|off
  awk '/q.db.Query\(ctx, listJournals,/{f=1;next} f&&/\)$/{exit} f{gsub(/[ \t,]/,""); sub(/^arg\./,""); print}' internal/store/ledger.sql.go |
  while read -r n; do case $n in
    UserID) printf "'$UID_'";; AccountID) printf "%s" "$1";; MaxRows) printf 21;;
    BeforeAt) [ "$2" = on ] && printf ":'c_at'" || printf NULL;; BeforeCreatedAt) [ "$2" = on ] && printf ":'c_cr'" || printf NULL;;
    BeforeNotReversal) [ "$2" = on ] && printf ":'c_nr'" || printf NULL;; BeforeID) [ "$2" = on ] && printf ":'c_id'" || printf NULL;;
    *) printf NULL;; esac; printf ", "; done | sed 's/, $//'
}
{
cat <<SQL
\\set ON_ERROR_STOP on
\\timing off
PREPARE lj AS $SQL;
SELECT occurred_at AS c_at, created_at AS c_cr, type <> 'REVERSAL' AS c_nr, id AS c_id FROM journal_entries
 WHERE user_id = '$UID_' ORDER BY occurred_at DESC, created_at DESC, type <> 'REVERSAL' DESC, id DESC OFFSET 6000 LIMIT 1 \\gset
\\echo ===== page 1 (wallet filter)
EXPLAIN (ANALYZE, BUFFERS) EXECUTE lj($(args "'$ACC'" off));
\\echo ===== middle page (wallet filter)
EXPLAIN (ANALYZE, BUFFERS) EXECUTE lj($(args "'$ACC'" on));
\\echo ===== page 1 (no account filter)
EXPLAIN (ANALYZE, BUFFERS) EXECUTE lj($(args NULL off));
SQL
} | docker exec -i "$C" psql -U simpul -d "$DB" -X
