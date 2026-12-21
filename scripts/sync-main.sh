#!/bin/sh
# Merge origin/main into the current branch and regenerate the generated files instead of
# resolving them by hand. Stops, with the merge still open, when a hand-written file conflicts.
set -eu
gen_re='(^|/)(api\.gen\.go|[a-z_]+\.sql\.go|api_client_dart/|SIMPUL-SPEC-v1\.0\.md|l10n/gen/)'
gen_paths='apps/api/internal/httpapi/api.gen.go apps/api/internal/store packages/api_client_dart docs/SIMPUL-SPEC-v1.0.md apps/mobile/lib/l10n/gen'
# Hand-written files where tickets add keys, ids or table rows side by side.
additive_re='(app_[a-z]+\.arb|semantics_ids\.dart|spec\/16-[a-z-]+\.md)$'

if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
  echo "Tracked changes in the working tree: commit them first." >&2; exit 1
fi
git fetch -q origin main
if git merge-base --is-ancestor origin/main HEAD; then echo "already up to date"; exit 0; fi

git merge --no-edit origin/main >/dev/null 2>&1 || true
merging=false
git rev-parse -q --verify MERGE_HEAD >/dev/null && merging=true
if [ "$merging" = false ] && ! git merge-base --is-ancestor origin/main HEAD; then
  echo "git merge failed for a reason other than conflicts." >&2; exit 1
fi

conflicts=$(git diff --name-only --diff-filter=U)
generated=$(echo "$conflicts" | grep -E "$gen_re" || true)
hand=$(echo "$conflicts" | grep -vE "$gen_re" | sed '/^$/d' || true)
if [ -n "$generated" ]; then
  echo "$generated" | while IFS= read -r f; do git checkout --theirs -- "$f"; done
fi
additive=$(echo "$hand" | grep -E "$additive_re" || true)
if [ -n "$additive" ]; then
  # shellcheck disable=SC2086
  resolved=$(python3 scripts/merge_disjoint.py $additive | tee /dev/stderr | sed -n 's/^resolved //p')
  for f in $resolved; do git add -- "$f"; done
  hand=$(echo "$hand" | grep -vxF "$resolved" | sed '/^$/d' || true)
fi
if echo "$conflicts" | grep -q 'l10n/'; then
  # The generated localizations follow the ARB files, which are final by now.
  command -v flutter >/dev/null || { echo "flutter not found: run 'flutter gen-l10n' in apps/mobile, then re-run." >&2; exit 1; }
  (cd apps/mobile && flutter gen-l10n >/dev/null)
fi
make generate || { echo "make generate failed; the merge is still open." >&2; exit 1; }
make spec || { echo "make spec failed; the merge is still open." >&2; exit 1; }
for p in $gen_paths; do [ -e "$p" ] && git add -- "$p"; done
if [ -n "$hand" ]; then
  echo "Hand-written conflicts left. Resolve them, git add them, and commit:" >&2
  echo "$hand" >&2; exit 1
fi
if [ "$merging" = true ]; then
  git commit -q --no-edit
elif ! git diff --cached --quiet; then
  git commit -q -m "chore: regenerate after merging main"
fi
echo "synced with origin/main"
