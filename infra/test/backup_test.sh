#!/usr/bin/env bash
# Tests infra/backup against a real PostgreSQL and the real schema. age and rclone are stubbed (infra/test/stubs),
# so encryption and R2 itself are not covered. SKIP_BUILD=1 reuses simpul-api:smoke.
set -euo pipefail

unset API_IMAGE API_TAG API_HOST_PORT APP_ENV APP_ORIGIN LOG_LEVEL POSTGRES_PASSWORD JWT_SECRET CARD_ENC_KEY

root="$(cd "$(dirname "$0")/../.." && pwd)"
compose=(docker compose -f "$root/infra/docker-compose.yml" -p simpul-backuptest --env-file "$root/infra/test/smoke.env")
export API_HOST_PORT=18091

fail() { echo "FAIL: $*" >&2; exit 1; }

trap '"${compose[@]}" down -v >/dev/null 2>&1' EXIT

if [ "${SKIP_BUILD:-0}" != 1 ]; then
  docker build -q -t simpul-api:smoke "$root/apps/api" >/dev/null
fi

"${compose[@]}" down -v >/dev/null 2>&1
"${compose[@]}" up -d --wait >/dev/null

sql() { "${compose[@]}" exec -T postgres psql -v ON_ERROR_STOP=1 -U simpul -d simpul -tAc "$1"; }
for _ in $(seq 30); do
  [ "$(sql "SELECT to_regclass('member_cards') IS NOT NULL" 2>/dev/null)" = t ] && break
  sleep 1
done
sql "INSERT INTO users (email, password_hash, display_name) VALUES ('drill@example.com', 'x', 'Drill')" >/dev/null ||
  fail "seed user"

image="$(grep -m1 -o 'postgres:16-alpine@sha256:[0-9a-f]*' "$root/infra/docker-compose.yml" || echo postgres:16-alpine)"
docker run --rm -i \
  --network simpul-backuptest_default \
  -v "$root/infra/backup:/backup:ro" \
  -v "$root/infra/test/stubs:/stubs:ro" \
  -e PGHOST=postgres -e PGUSER=simpul -e PGDATABASE=simpul -e PGPASSWORD="$(sed -n 's/^POSTGRES_PASSWORD=//p' "$root/infra/test/smoke.env")" \
  -e BACKUP_REMOTE=/remote -e AGE_RECIPIENT=age1stub \
  --entrypoint sh "$image" -s <"$root/infra/test/backup_cases.sh"

echo "PASS: backup and restore drill"
