#!/usr/bin/env bash
# docker compose for one hosted environment. usage: compose.sh <staging|prod> <compose arguments>
set -euo pipefail

env="${1:-}"
[ "$env" = staging ] || [ "$env" = prod ] || { echo "usage: compose.sh <staging|prod> <compose arguments>" >&2; exit 2; }
shift

infra="$(cd "$(dirname "$0")/.." && pwd)"
# The api workflow pushes :staging and :prod; deploy.sh keeps the local copy of the tag on the image it accepted.
export API_IMAGE="${DEPLOY_IMAGE:-ghcr.io/radityawisnucn/simpul-api}" API_TAG="$env" APP_ENV="$env"
exec docker compose -f "$infra/docker-compose.yml" -f "$infra/docker-compose.deploy.yml" \
  -p "${SIMPUL_PROJECT:-simpul-$env}" --env-file "${SIMPUL_ENV_FILE:-$infra/.env.$env}" "$@"
