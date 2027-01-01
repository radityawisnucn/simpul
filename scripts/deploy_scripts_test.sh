#!/usr/bin/env bash
# Tests scripts/release-guard.sh and scripts/staging with a throwaway git repo and fake docker, date and sleep.
# No network, no containers. Needs git and node.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }
# expect <exit status> <case> <command...>
expect() {
  local want=$1 what=$2 got=0
  shift 2
  "$@" >"$tmp/out" 2>&1 || got=$?
  [ "$got" = "$want" ] || { cat "$tmp/out" >&2; fail "$what: exit $got, want $want"; }
}

# A release is the newest v* tag on main.
git init -q -b main "$tmp/repo"
cd "$tmp/repo"
commit() { git -c user.name=t -c user.email=t@example.test -c commit.gpgsign=false commit -q --allow-empty -m "$1"; }
tag() { git -c tag.gpgsign=false tag "$1"; }
commit one && tag v1.2.0
commit two && tag v1.10.0
git update-ref refs/remotes/origin/main HEAD
expect 0 "newest tag on main" "$here/release-guard.sh" v1.10.0
expect 1 "older tag" "$here/release-guard.sh" v1.2.0
git checkout -q -b side
commit side && tag v2.0.0
expect 1 "tag that is not on main" "$here/release-guard.sh" v2.0.0
expect 0 "a stray tag off main does not block releases" "$here/release-guard.sh" v1.10.0
git checkout -q main
commit rc && tag v1.11.0-rc1
commit final && tag v1.11.0
git update-ref refs/remotes/origin/main HEAD
expect 0 "a release is newer than its release candidate" "$here/release-guard.sh" v1.11.0

mkdir "$tmp/bin"
cat >"$tmp/bin/date" <<'EOF'
#!/bin/sh
echo "$FAKE_NOW"
EOF
cat >"$tmp/bin/sleep" <<'EOF'
#!/bin/sh
echo "slept $1"
EOF
# A database is a file: dropdb removes it, createdb makes it, psql needs it.
cat >"$tmp/bin/docker" <<'EOF'
#!/bin/sh
echo "$*" >>"$FAKE/docker.log"
case "$*" in
  ps*service=api*) echo api-id ;;
  ps*) echo db-id ;;
  inspect*) echo APP_ENV=staging ;;
  *dropdb*) [ "${DROP_FAILS:-0}" = 0 ] && rm -f "$FAKE/database" ;;
  *createdb*) [ "${CREATE_FAILS:-0}" = 0 ] && touch "$FAKE/database" ;;
  *psql*) [ -f "$FAKE/database" ] ;;
esac
EOF
chmod +x "$tmp/bin/"*
export FAKE="$tmp"

# waits <weekday hour minute second> <expected output>
waits() {
  local got
  got="$(FAKE_NOW="$1" PATH="$tmp/bin:$PATH" "$here/staging/wait-for-wipe.sh" | grep '^slept' || true)"
  [ "$got" = "$2" ] || fail "wait at '$1': '$got', want '$2'"
}
waits "7 20 25 00" "slept 600"
waits "7 20 20 00" "slept 900"
waits "7 20 34 09" "slept 51"
waits "7 20 19 59" ""
waits "7 20 35 00" ""
waits "1 20 25 00" ""
waits "7 09 08 09" ""

# wipe <case> <exit status> <api started again: yes|no>
wipe() {
  : >"$tmp/docker.log"
  touch "$tmp/database"
  expect "$2" "$1" env PATH="$tmp/bin:$PATH" "$here/staging/wipe.sh"
  local started=no
  grep -qx 'start api-id' "$tmp/docker.log" && started=yes
  [ "$started" = "$3" ] || fail "$1: api started again = $started, want $3"
}
wipe "wipe" 0 yes
DROP_FAILS=1 wipe "drop fails, the database is still there" 1 yes
CREATE_FAILS=1 wipe "create fails after the drop" 1 no

# The seed deletes and creates an account, so it only talks to staging over https, or to this machine.
export SEED_PASSWORD=not-a-real-password
for url in https://api.simpul.my.id/api/v1 http://api-staging.simpul.my.id/api/v1 \
  https://api-staging.example.test/api/v1 https://localhost.example.test/api/v1; do
  expect 2 "seed must refuse $url" node "$here/staging/seed.mjs" "$url"
done
expect 1 "seed accepts localhost (nothing listens there)" node "$here/staging/seed.mjs" http://localhost:1/api/v1

echo "PASS: deploy scripts"
