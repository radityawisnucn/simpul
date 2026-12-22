#!/bin/sh
# Dump the database (PG* variables), encrypt it with age, upload it and prune old copies (ADR-0009: 14 daily, 8 weekly).
# shellcheck disable=SC3040 # busybox ash has pipefail
set -euo pipefail
: "${BACKUP_REMOTE:?}" "${AGE_RECIPIENT:?}"

# One run at a time: a manual one must not collide with the nightly one while uploading or pruning.
exec 9>/tmp/backup.lock
flock 9

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

stamp="$(date -u +%Y%m%dT%H%M%SZ)"
pg_dump -Fc | age -r "$AGE_RECIPIENT" -o "$tmp/db.age"

rclone copyto "$tmp/db.age" "$BACKUP_REMOTE/daily/simpul-$stamp.dump.age"
# The first backup of an ISO week is kept as that week's copy.
rclone copyto --ignore-existing "$tmp/db.age" "$BACKUP_REMOTE/weekly/simpul-$(date -u +%G-W%V).dump.age"

# Keeps the newest $2 by name, so nothing expires while backups are not running.
prune() {
  rclone lsf "$BACKUP_REMOTE/$1" --files-only | sort -r | tail -n +"$(($2 + 1))" | while IFS= read -r name; do
    rclone deletefile "$BACKUP_REMOTE/$1/$name"
  done
}
prune daily 14
prune weekly 8

echo "backup ok: daily/simpul-$stamp.dump.age"
