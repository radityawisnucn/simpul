#!/usr/bin/env bash
# A release is the newest v* tag on main: an older run, a re-run of one or a tag on an unmerged branch must not
# replace production. Needs a full clone with origin/main. usage: release-guard.sh <tag>
set -euo pipefail

tag="${1:?usage: release-guard.sh <tag>}"
git merge-base --is-ancestor "$tag^{commit}" origin/main ||
  { echo "::error::$tag is not on main"; exit 1; }
# versionsort.suffix puts v1.0.0-rc1 before v1.0.0.
newest="$(git -c versionsort.suffix=- for-each-ref --count=1 --sort=-v:refname --merged=origin/main \
  --format='%(refname:short)' 'refs/tags/v*')"
[ "$tag" = "$newest" ] ||
  { echo "::error::$tag is not the newest release tag on main ($newest)"; exit 1; }
