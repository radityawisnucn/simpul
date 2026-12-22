#!/usr/bin/env bash
# Empties the staging database (spec 15.1). Runs on the staging host: GitHub has no way in (ADR-0009).
# The api applies the migrations again when it starts; the staging-reset workflow then seeds it.
# Usage: scripts/staging/wipe.sh [compose project, default simpul-staging]
set -euo pipefail

project="${1:-simpul-staging}"
container() {
  docker ps -aq -f "label=com.docker.compose.project=$project" -f "label=com.docker.compose.service=$1"
}
api="$(container api)"
db="$(container postgres)"
if [ -z "$api" ] || [ -z "$db" ]; then
  echo "no api and postgres containers in compose project $project" >&2
  exit 1
fi
env="$(docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$api")"
grep -qx 'APP_ENV=staging' <<<"$env" || { echo "refusing: $project does not run APP_ENV=staging" >&2; exit 1; }

docker stop "$api" >/dev/null
trap 'docker start "$api" >/dev/null' EXIT
docker exec "$db" dropdb -U simpul --force simpul
docker exec "$db" createdb -U simpul simpul
echo "wiped the database of $project"
