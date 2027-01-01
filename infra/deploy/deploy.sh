#!/usr/bin/env bash
# Pull-based deploy (ADR-0009): if ghcr.io/.../simpul-api:<env> changed, restart the api on it, check
# /health/ready and go back to the previous image if it does not get there. usage: deploy.sh <staging|prod>
set -euo pipefail

env="${1:?usage: deploy.sh <staging|prod>}"
dir="$(cd "$(dirname "$0")" && pwd)"
ref="${DEPLOY_IMAGE:-ghcr.io/radityawisnucn/simpul-api}:$env"
state="${SIMPUL_STATE_DIR:-$dir/state}"
failed="$state/$env.failed" # a release that did not become ready while the previous image did
passed="$state/$env.ok"     # the last image that answered ready
compose=("$dir/compose.sh" "$env")

log() { echo "deploy $env: $*"; }
read_state() { if [ -f "$1" ]; then cat "$1"; fi; }

mkdir -p "$state"
[ "${SKIP_PULL:-0}" = 1 ] || docker pull -q "$ref" >/dev/null
new="$(docker image inspect -f '{{.Id}}' "$ref")"

container="$("${compose[@]}" ps -aq api)"
previous=""
[ -z "$container" ] || previous="$(docker inspect -f '{{.Image}}' "$container")"
good="$(read_state "$passed")"

# Starts the api on image $1 and succeeds once it answers ready, which records it as good.
start() {
  docker tag "$1" "$ref"
  "${compose[@]}" up -d api || return 1
  for _ in $(seq "${READY_TIMEOUT:-90}"); do
    if address="$("${compose[@]}" port api 8080 2>/dev/null)" &&
      curl -fsS --max-time 2 "http://$address/api/v1/health/ready" >/dev/null 2>&1; then
      echo "$1" >"$passed"
      docker tag "$1" "$ref-good" # a local tag only, so "docker image prune" keeps the rollback image
      return 0
    fi
    sleep 1
  done
  return 1
}

if [ "$new" = "$previous" ]; then
  # Running and checked: nothing to do. Running but never checked (an interrupted run): check it below.
  [ "$new" != "$good" ] || exit 0
elif [ "$new" = "$(read_state "$failed")" ]; then
  # A release that already failed waits for the next one. The pull moved the tag back to it; a manual "up" must not start it.
  if [ -n "$previous" ]; then
    docker tag "$previous" "$ref"
  elif [ -n "$good" ]; then
    log "no api container, starting the last good image $good"
    start "$good" || exit 2
  fi
  exit 0
fi

# Where to go back to: the running image, or the last good one when the running image is the one being checked.
target="$previous"
if [ -z "$target" ] || [ "$target" = "$new" ]; then target="$good"; fi
[ "$target" != "$new" ] || target=""

log "starting $new"
if start "$new"; then
  rm -f "$failed"
  log "ready"
  exit 0
fi

log "not ready, last api log lines follow"
"${compose[@]}" logs --tail 30 api || true

if [ -z "$target" ]; then
  # Nothing healthy to compare with, so the release cannot be blamed: the next run checks it again.
  log "no previous image to roll back to"
  exit 1
fi
log "rolling back to $target"
# If the previous image fails too, the cause is outside the release (database, disk): try again next run.
start "$target" || { log "ROLLBACK FAILED, the api is down"; exit 2; }
echo "$new" >"$failed"
log "rolled back"
exit 1
