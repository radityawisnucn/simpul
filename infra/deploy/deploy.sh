#!/usr/bin/env bash
# Pull-based deploy (ADR-0009): if ghcr.io/.../simpul-api:<env> changed, restart the api on it, check
# /health/ready and go back to the previous image if it does not get there. usage: deploy.sh <staging|prod>
set -euo pipefail

env="${1:?usage: deploy.sh <staging|prod>}"
dir="$(cd "$(dirname "$0")" && pwd)"
ref="${DEPLOY_IMAGE:-ghcr.io/radityawisnucn/simpul-api}:$env"
failed="${SIMPUL_STATE_DIR:-$dir/state}/$env.failed"
compose=("$dir/compose.sh" "$env")

log() { echo "deploy $env: $*"; }

[ "${SKIP_PULL:-0}" = 1 ] || docker pull -q "$ref" >/dev/null
new="$(docker image inspect -f '{{.Id}}' "$ref")"

container="$("${compose[@]}" ps -aq api)"
previous=""
[ -z "$container" ] || previous="$(docker inspect -f '{{.Image}}' "$container")"

[ "$new" != "$previous" ] || exit 0
# A release that already failed waits for the next one instead of being retried every run.
if [ -f "$failed" ] && [ "$(cat "$failed")" = "$new" ]; then
  # The pull moved the tag back to it; a manual "up" must not start it.
  [ -z "$previous" ] || docker tag "$previous" "$ref"
  exit 0
fi

# Starts the api on image $1 and succeeds once it answers ready.
start() {
  docker tag "$1" "$ref"
  "${compose[@]}" up -d api || return 1
  for _ in $(seq "${READY_TIMEOUT:-90}"); do
    if address="$("${compose[@]}" port api 8080 2>/dev/null)" &&
      curl -fsS --max-time 2 "http://$address/api/v1/health/ready" >/dev/null 2>&1; then
      return 0
    fi
    sleep 1
  done
  return 1
}

log "starting $new"
if start "$new"; then
  rm -f "$failed"
  log "ready"
  exit 0
fi

log "not ready, last api log lines follow"
"${compose[@]}" logs --tail 30 api || true
mkdir -p "$(dirname "$failed")"
echo "$new" >"$failed"

[ -n "$previous" ] || { log "no previous image to roll back to"; exit 1; }
log "rolling back to $previous"
start "$previous" || { log "ROLLBACK FAILED, the api is down"; exit 2; }
log "rolled back"
exit 1
