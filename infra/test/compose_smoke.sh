#!/usr/bin/env bash
# Smoke test for the api image and infra/docker-compose.yml. SKIP_BUILD=1 reuses simpul-api:smoke (CI builds it).
set -euo pipefail

# Compose prefers shell variables over --env-file; only smoke.env may configure this run.
unset API_IMAGE API_TAG API_HOST_PORT APP_ENV APP_ORIGIN LOG_LEVEL POSTGRES_PASSWORD JWT_SECRET CARD_ENC_KEY

root="$(cd "$(dirname "$0")/../.." && pwd)"
compose=(docker compose -f "$root/infra/docker-compose.yml" -p simpul-smoke --env-file "$root/infra/test/smoke.env")
base="http://127.0.0.1:18090/api/v1"

fail() { echo "FAIL: $*" >&2; exit 1; }

wait_ready() {
  for _ in $(seq 30); do
    if body="$(curl -fsS "$base/health/ready" 2>/dev/null)"; then
      [ "$body" = '{"status":"ok"}' ] || fail "ready body = $body"
      return 0
    fi
    sleep 1
  done
  "${compose[@]}" logs api >&2
  fail "api not ready within 30s"
}

trap '"${compose[@]}" down -v >/dev/null 2>&1' EXIT

if [ "${SKIP_BUILD:-0}" != 1 ]; then
  docker build -q -t simpul-api:smoke "$root/apps/api" >/dev/null
fi

# A run killed before its trap leaves the volume behind; start from an empty database.
"${compose[@]}" down -v >/dev/null 2>&1
"${compose[@]}" up -d --wait >/dev/null
wait_ready
restarts="$(docker inspect -f '{{.RestartCount}}' "$("${compose[@]}" ps -q api)")"
[ "$restarts" = 0 ] || fail "api restarted $restarts times before ready"

status="$(curl -s -o /dev/null -w '%{http_code}' -X POST -H 'X-Client: android' "$base/auth/demo")"
[ "$status" = 201 ] || fail "POST /auth/demo = $status, want 201"

port="$("${compose[@]}" port api 8080)"
[[ "$port" == 127.0.0.1:* ]] || fail "api published on $port, want 127.0.0.1 only"

user="$(docker image inspect -f '{{.Config.User}}' simpul-api:smoke)"
[ "$user" = nonroot:nonroot ] || [ "$user" = nonroot ] || fail "image user = '$user', want nonroot"

probe="$(docker create simpul-api:smoke)"
leaked="$(docker export "$probe" | tar -t | grep -E '(^|/)\.env|coverage|\.out$' || true)"
docker container remove "$probe" >/dev/null
[ -z "$leaked" ] || fail "image contains files that must stay out: $leaked"

# down without -v recreates the containers; only the named volume can carry the user across.
"${compose[@]}" down >/dev/null 2>&1
"${compose[@]}" up -d --wait >/dev/null
wait_ready
users="$("${compose[@]}" exec -T postgres psql -U simpul -d simpul -tAc 'SELECT count(*) FROM users')"
[ "$users" -ge 1 ] || fail "users after restart = $users, want >= 1"

echo "PASS: compose smoke"
