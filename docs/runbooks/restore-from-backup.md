# Runbook: backups and restore

The `backup` service dumps each environment's database at 19:15 UTC (02:15 WIB), encrypts it with age and uploads it to that environment's own R2 bucket, under `<staging|prod>/`: `daily/` keeps 14, `weekly/` keeps 8 (the first of each ISO week). Server commands run in `/opt/simpul`, with `C="infra/deploy/compose.sh prod"`.

**The age private key is never stored on the server.** It stays in the password manager and on your own computer, where backups are decrypted.

**Dumps are encrypted, not signed.** Anyone who can write to the bucket and knows the public age key can put a crafted dump there, and restoring it can run code as the database superuser. So only the server holds a write token, and only for its own bucket; if the server or that token may be compromised, revoke the token and distrust every object written since. The drill restores as an ordinary database role, which stops such code while testing but not in a real restore.

Nothing alerts when a backup fails. Check on the server weekly, or at least at every drill:

```bash
$C logs --since 48h backup        # expect "backup ok"
$C exec backup sh -c 'rclone lsf "$BACKUP_REMOTE/daily"'
$C exec backup backup.sh          # take one now
```

## Once, on your computer

In a checkout of the repo, build the same backup image: `docker build -t simpul-backup infra/backup`.

Save `~/simpul-r2-prod.env` (`chmod 600`) with an R2 token that may only **read** the production bucket:

```
RCLONE_CONFIG_R2_TYPE=s3
RCLONE_CONFIG_R2_PROVIDER=Cloudflare
RCLONE_CONFIG_R2_ENDPOINT=https://<account id>.r2.cloudflarestorage.com
RCLONE_CONFIG_R2_ACCESS_KEY_ID=
RCLONE_CONFIG_R2_SECRET_ACCESS_KEY=
RCLONE_CONFIG_R2_NO_CHECK_BUCKET=true
```

## Restore drill (each milestone, ADR-0009)

On your computer, in the folder that holds `simpul-backup.key`:

```bash
docker run --rm --env-file ~/simpul-r2-prod.env -e APP_ENV=prod -e BACKUP_REMOTE=r2:<prod bucket>/prod \
  -v "$PWD/simpul-backup.key:/run/age.key:ro" simpul-backup restore-drill.sh /run/age.key
```

It restores the newest daily backup into a throwaway PostgreSQL inside that container and prints `PASS: <object> schema=<n> users=<n> journals=<n> drift=0`. It fails when the newest backup is older than 48 h, the key cannot open it, the restore has an error, a balance disagrees with its postings, or a production backup has no users (so create your own account before the first drill). Add an object name (`weekly/...`) to test an older one. Write the date and the PASS line in the milestone notes.

## Real restore

This replaces the live data. Everything written after the backup is lost (up to a day). The old database is kept until the restored one is confirmed.

**1. On the server**, stop everything that writes (stopping the timer alone would leave a deploy that is already running, which can start the api again). `backup` stays stopped until the restore is confirmed, so it cannot upload a half-restored or empty database.

```bash
systemctl stop simpul-deploy@prod.timer simpul-deploy@prod.service
$C stop api backup
```

**2. On your computer**, pick a backup, drill that exact object, then decrypt it and copy the dump over.

```bash
docker run --rm --env-file ~/simpul-r2-prod.env simpul-backup rclone lsf r2:<prod bucket>/prod/daily

set -o pipefail
umask 077
docker run --rm --env-file ~/simpul-r2-prod.env -e APP_ENV=prod -e BACKUP_REMOTE=r2:<prod bucket>/prod \
  -v "$PWD/simpul-backup.key:/run/age.key:ro" simpul-backup restore-drill.sh /run/age.key daily/<NAME> &&
docker run --rm --env-file ~/simpul-r2-prod.env -v "$PWD/simpul-backup.key:/run/age.key:ro" simpul-backup \
  sh -c 'set -o pipefail; rclone cat r2:<prod bucket>/prod/daily/<NAME> | age -d -i /run/age.key' > restore.dump &&
  test -s restore.dump &&
  scp restore.dump root@<host>:/root/restore.dump
rm restore.dump
```

**3. On the server**, run this as one block. Each line runs only if the one before worked, so the live database is not touched unless the dump is readable.

```bash
set -o pipefail
test -s /root/restore.dump &&
  $C exec -T postgres pg_restore -l < /root/restore.dump > /dev/null &&
  $C exec -T postgres psql -v ON_ERROR_STOP=1 -U simpul -d postgres -c 'ALTER DATABASE simpul RENAME TO simpul_before_restore' &&
  $C exec -T postgres createdb -U simpul simpul &&
  $C exec -T postgres pg_restore -U simpul -d simpul --exit-on-error --no-owner < /root/restore.dump &&
  $C start api &&
  echo RESTORED
```

No `RESTORED` after the rename went through? Put the old database back:

```bash
$C exec -T postgres dropdb -U simpul --if-exists simpul
$C exec -T postgres psql -U simpul -d postgres -c 'ALTER DATABASE simpul_before_restore RENAME TO simpul'
$C start api
```

**4. Confirm**, then turn the rest back on.

1. `curl -fsS http://127.0.0.1:18080/api/v1/health/ready`, run the [reconciliation check](reconciliation-drift.md) and sign in once.
2. `rm /root/restore.dump`
3. `$C up -d backup && systemctl start simpul-deploy@prod.timer`
4. After a few good days: `$C exec postgres dropdb -U simpul simpul_before_restore`

On a new host, follow [move to a VPS](move-to-vps.md), which uses these steps.
