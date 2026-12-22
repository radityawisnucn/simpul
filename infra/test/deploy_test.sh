#!/usr/bin/env bash
# Tests infra/deploy and the staging/prod compose overlay with local images instead of GHCR.
# cloudflared and backup are configured but never started. SKIP_BUILD=1 reuses simpul-api:smoke.
set -euo pipefail

unset API_IMAGE API_TAG API_HOST_PORT APP_ENV APP_ORIGIN LOG_LEVEL POSTGRES_PASSWORD JWT_SECRET CARD_ENC_KEY \
  GOOGLE_CLIENT_IDS RESEND_API_KEY MAIL_FROM COMPOSE_SUBNET TUNNEL_TOKEN

root="$(cd "$(dirname "$0")/../.." && pwd)"
tmp="$(mktemp -d)"
export SIMPUL_PROJECT=simpul-deploytest SIMPUL_ENV_FILE="$tmp/env" SIMPUL_STATE_DIR="$tmp/state"
export SKIP_PULL=1 READY_TIMEOUT=25
compose=("$root/infra/deploy/compose.sh" staging)
src=simpul-deploytest-src:staging

fail() { echo "FAIL: $*" >&2; exit 1; }

cleanup() {
  "${compose[@]}" down -v >/dev/null 2>&1 || true
  docker image rm "$src" "$src-good" \
    simpul-deploytest-img:v1 simpul-deploytest-img:v2 simpul-deploytest-img:bad simpul-deploytest-img:v3 simpul-deploytest-img:v4 >/dev/null 2>&1 || true
  rm -rf "$tmp"
}
trap cleanup EXIT

# APP_ENV stays "local" in the file: compose.sh must set it from its argument.
sed -e 's/^APP_ENV=.*/APP_ENV=local/' -e 's/^API_HOST_PORT=.*/API_HOST_PORT=18092/' \
  -e 's/^GOOGLE_CLIENT_IDS=.*/GOOGLE_CLIENT_IDS=test.apps.googleusercontent.com/' \
  -e 's/^RESEND_API_KEY=.*/RESEND_API_KEY=not-a-real-key/' -e 's/^MAIL_FROM=.*/MAIL_FROM=staging@example.com/' \
  "$root/infra/test/smoke.env" >"$tmp/env"
cat >>"$tmp/env" <<'ENV'
COMPOSE_SUBNET=172.31.254.0/24
TUNNEL_TOKEN=not-a-real-token
R2_ENDPOINT=https://example.invalid
R2_ACCESS_KEY_ID=not-a-real-id
R2_SECRET_ACCESS_KEY=not-a-real-secret
R2_BUCKET=none
AGE_RECIPIENT=age1stub
RATE_LIMITS=auth=11,user=121
ENV

if [ "${SKIP_BUILD:-0}" != 1 ]; then
  docker build -q -t simpul-api:smoke "$root/apps/api" >/dev/null
fi

# Images that differ only in a label, and one that starts and then crash-loops (only the readiness check can catch
# that). Committed from stopped containers, not built: CI's buildx builder cannot see local images.
variant() { # name, base image, image change
  local from
  from="$(docker create "$2")"
  docker commit --change "$3" "$from" "simpul-deploytest-img:$1" >/dev/null
  docker rm "$from" >/dev/null
}
for v in v1 v2 v3 v4; do variant "$v" simpul-api:smoke "LABEL deploytest=$v"; done
variant bad "$(grep -m1 -o 'postgres:16-alpine[^ ]*' "$root/infra/docker-compose.yml")" 'ENTRYPOINT ["false"]'

publish() { docker tag "simpul-deploytest-img:$1" "$src"; }
id_of() { docker image inspect -f '{{.Id}}' "simpul-deploytest-img:$1"; }
container() { "${compose[@]}" ps -aq api; }
running_image() { docker inspect -f '{{.Image}}' "$(container)"; }
ready() { curl -fsS "http://127.0.0.1:18092/api/v1/health/ready" >/dev/null 2>&1; }
deploy() { "$root/infra/deploy/deploy.sh" staging; }
marker="$SIMPUL_STATE_DIR/staging.failed"
admin() { "${compose[@]}" exec -T postgres psql -v ON_ERROR_STOP=1 -U simpul -d postgres -qtAc "$1" >/dev/null; }
# An outage that no image can do anything about: the server runs, the database refuses the api.
db_down() {
  admin "ALTER DATABASE simpul ALLOW_CONNECTIONS false"
  admin "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = 'simpul'"
}
db_up() { admin "ALTER DATABASE simpul ALLOW_CONNECTIONS true"; }

# The hosted projects run the GHCR tag of their environment (the workflows push it).
for e in staging prod; do
  "$root/infra/deploy/compose.sh" "$e" config --images | grep -qx "ghcr.io/radityawisnucn/simpul-api:$e" ||
    fail "$e does not run ghcr.io/radityawisnucn/simpul-api:$e"
done
export DEPLOY_IMAGE="${src%:*}"

"${compose[@]}" down -v >/dev/null 2>&1
"${compose[@]}" config -q || fail "staging compose config"
# Only cloudflared shares the network whose addresses the api trusts for the client IP.
trusted="$("${compose[@]}" config --format json | python3 -c '
import json, sys
c = json.load(sys.stdin)
cidr = c["services"]["api"]["environment"]["TRUSTED_PROXY_CIDRS"]
nets = {k for k, v in c["networks"].items() if any(s.get("subnet") == cidr for s in (v.get("ipam") or {}).get("config", []))}
print(*sorted(n for n, s in c["services"].items() if nets & set(s.get("networks") or {})))
')"
[ "$trusted" = "api cloudflared" ] || fail "containers on the trusted proxy network: $trusted"
SIMPUL_PROJECT=simpul-deploytest-prod "$root/infra/deploy/compose.sh" prod config -q || fail "prod compose config"
"$root/infra/deploy/compose.sh" nope config -q >/dev/null 2>&1 && fail "unknown environment accepted"

publish v1
deploy || fail "first deploy"
[ "$(running_image)" = "$(id_of v1)" ] || fail "first deploy runs the wrong image"
ready || fail "not ready after first deploy"
env="$(docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$(container)")"
grep -qx 'TRUSTED_PROXY_CIDRS=172.31.254.0/24' <<<"$env" || fail "TRUSTED_PROXY_CIDRS not the compose subnet"
grep -qx 'CLIENT_IP_HEADER=CF-Connecting-IP' <<<"$env" || fail "CLIENT_IP_HEADER not set"
grep -qx 'APP_ENV=staging' <<<"$env" || fail "APP_ENV not taken from compose.sh"
grep -qx 'RATE_LIMITS=auth=11,user=121' <<<"$env" || fail "RATE_LIMITS not passed to the api"

first="$(container)"
deploy || fail "deploy with no new image"
[ "$(container)" = "$first" ] || fail "container recreated with no new image"

publish v2
deploy || fail "upgrade"
[ "$(running_image)" = "$(id_of v2)" ] || fail "upgrade did not switch image"
# A second tag keeps the last good image through "docker image prune".
[ "$(docker image inspect -f '{{.Id}}' "$src-good")" = "$(id_of v2)" ] || fail "last good image not pinned"

publish bad
deploy && fail "deploy of a broken image reported success"
[ "$(running_image)" = "$(id_of v2)" ] || fail "no rollback to the previous image"
ready || fail "not ready after rollback"

kept="$(container)"
publish bad # what the next docker pull does: the tag moves back to the broken image
deploy || fail "known-bad image should be skipped quietly"
[ "$(docker image inspect -f '{{.Id}}' "$src")" = "$(id_of v2)" ] ||
  fail "a manual 'up' would start the broken image"
[ "$(container)" = "$kept" ] || fail "known-bad image deployed again"

publish v3
deploy || fail "deploy after a bad image"
[ "$(running_image)" = "$(id_of v3)" ] || fail "fix not deployed"

# A run that died between "up" and the readiness check leaves an unchecked image running.
publish bad
rm "$marker" 2>/dev/null || true
"${compose[@]}" up -d api >/dev/null 2>&1
deploy && fail "an unchecked broken image was trusted"
[ "$(running_image)" = "$(id_of v3)" ] || fail "no rollback to the last good image"
ready || fail "not ready after rolling back the unchecked image"
[ "$(cat "$marker")" = "$(id_of bad)" ] || fail "unchecked broken image not remembered"

# The container is gone while the published release is a known-bad one: the last good image starts.
"${compose[@]}" rm -sf api >/dev/null 2>&1
publish bad
deploy || fail "no container and a known-bad release"
[ "$(running_image)" = "$(id_of v3)" ] || fail "the api stayed down"
ready || fail "not ready after starting the last good image"

# During an outage both images fail: the new release must not be blacklisted for it.
publish v4
db_down
rc=0
deploy || rc=$?
[ "$rc" = 2 ] || fail "deploy during an outage exited $rc, want 2"
[ "$(cat "$marker")" != "$(id_of v4)" ] || fail "a release was blacklisted because of an outage"
db_up
publish v4 # the next docker pull
deploy || fail "release not deployed after the outage"
[ "$(running_image)" = "$(id_of v4)" ] || fail "release missing after the outage"

# First deploy (nothing to go back to) during an outage: the next run notices that it works after all.
"${compose[@]}" rm -sf api >/dev/null 2>&1
rm "$SIMPUL_STATE_DIR/staging.ok"
publish v2
db_down
deploy && fail "first deploy during an outage reported success"
[ ! -f "$marker" ] || fail "release blacklisted with no healthy image to compare it with"
db_up
READY_TIMEOUT=90 deploy || fail "first deploy not rechecked after the outage"
ready || fail "not ready after the recheck"
[ ! -f "$marker" ] || fail "marker left behind for a working image"

echo "PASS: deploy and rollback"
