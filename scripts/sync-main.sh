#!/bin/sh
# Merge origin/main into the current branch and regenerate the generated files instead of
# resolving them by hand. Stops, with the merge still open, when a hand-written file conflicts.
set -eu
gen_re='(^|/)(api\.gen\.go|[a-z_]+\.sql\.go|api_client_dart/|SIMPUL-SPEC-v1\.0\.md)'
gen_paths='apps/api/internal/httpapi/api.gen.go apps/api/internal/store packages/api_client_dart docs/SIMPUL-SPEC-v1.0.md'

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
