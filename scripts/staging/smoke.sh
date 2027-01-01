#!/usr/bin/env bash
# Staging smoke test (spec 15.3): wait until the api is ready, then health, demo, onboarding and one expense.
# usage: smoke.sh <api base url ending in /api/v1>
set -euo pipefail

url="${1:?usage: smoke.sh <api base url>}"
curl --fail --silent --show-error --max-time 10 --retry 20 --retry-delay 6 --retry-all-errors "$url/health/ready"
npx --yes newman@6.2.1 run "$(dirname "$0")/../../tests/smoke/smoke.postman_collection.json" --env-var "baseUrl=$url"
