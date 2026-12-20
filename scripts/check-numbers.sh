#!/bin/sh
# Fails when a decision id (spec 18) or a migration number is used twice.
set -eu
dup=$(grep -oE '^\| D-[0-9]+ ' docs/spec/18-decision-log-assumptions-backlog.md | sort | uniq -d || true)
[ -z "$dup" ] || { echo "Duplicate decision ids:"; echo "$dup"; exit 1; }
dup=$(ls apps/api/db/migrations | sed 's/_.*//' | sort | uniq -d || true)
[ -z "$dup" ] || { echo "Duplicate migration numbers:"; echo "$dup"; exit 1; }
