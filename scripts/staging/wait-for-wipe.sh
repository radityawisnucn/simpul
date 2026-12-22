#!/usr/bin/env bash
# The host empties the staging database on Sundays at 20:30 UTC (infra/deploy/simpul-staging-wipe.timer), which a
# GitHub concurrency group cannot lock against. Anything that uses staging sleeps through it: from 20:20, so a deploy
# and its smoke test end before the wipe, until 20:35.
set -euo pipefail

read -r day hour minute second <<<"$(date -u '+%u %H %M %S')"
now=$((10#$hour * 3600 + 10#$minute * 60 + 10#$second))
from=$((20 * 3600 + 20 * 60))
end=$((20 * 3600 + 35 * 60))
if [ "$day" = 7 ] && [ "$now" -ge "$from" ] && [ "$now" -lt "$end" ]; then
  echo "waiting for the weekly staging wipe to pass"
  sleep $((end - now))
fi
