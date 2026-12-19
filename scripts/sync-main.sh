#!/bin/sh
# Merge origin/main into the current branch and regenerate the generated files instead of
# resolving them by hand. Stops, with the merge still open, when a hand-written file conflicts.
set -eu
git fetch -q origin main
git merge --no-edit origin/main >/dev/null 2>&1 || true
generated=$(git diff --name-only --diff-filter=U | grep -E '(^|/)(api\.gen\.go|[a-z_]+\.sql\.go|api_client_dart/|SIMPUL-SPEC-v1\.0\.md)' || true)
[ -n "$generated" ] && echo "$generated" | xargs git checkout --theirs --
make generate
make spec
git add -A
left=$(git diff --name-only --diff-filter=U)
if [ -n "$left" ]; then
  echo "Hand-written conflicts left, resolve them, then 'git add' and commit:"; echo "$left"; exit 1
fi
git diff --cached --quiet || git commit -q --no-edit
echo "synced with origin/main"
