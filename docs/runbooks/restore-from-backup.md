# Runbook: backups and restore

The `backup` service dumps each environment's database at 19:15 UTC (02:15 WIB), encrypts it with age and uploads it to R2 under `<bucket>/<staging|prod>/`: `daily/` keeps 14, `weekly/` keeps 8 (the first of each ISO week). Commands run on the host in `/opt/simpul`, with `C="infra/deploy/compose.sh prod"`.

Nothing alerts when a backup fails. Check weekly, or at least at every drill:

```bash
$C logs --since 48h backup        # expect "backup ok"
$C exec backup sh -c 'rclone lsf "$BACKUP_REMOTE/daily"'
$C exec backup backup.sh          # take one now
```

## Restore drill (each milestone, ADR-0009)

Put the private key on the host for the drill only (`scp simpul-backup.key host:/root/age.key`), then:

```bash
$C run --rm --no-deps -v /root/age.key:/run/age.key:ro backup restore-drill.sh /run/age.key
rm /root/age.key
```

It restores the newest daily backup into a throwaway PostgreSQL inside that container, never the live one, and prints `PASS: <object> schema=<n> users=<n> journals=<n> drift=0`. It fails when the newest backup is older than 48 h, the key cannot open it, the restore has an error, or a balance disagrees with its postings. Add an object name (`weekly/...`) to test an older one. Write the date and the PASS line in the milestone notes.

## Real restore

This replaces the live data. Everything written after the backup is lost (up to a day). Keep the old database until the restored one is confirmed.

```bash
systemctl stop simpul-deploy@prod.timer
$C stop api
$C exec backup backup.sh                                  # if the database still answers
$C exec backup sh -c 'rclone lsf "$BACKUP_REMOTE/daily"'  # pick NAME (not the one just taken)
$C stop backup

umask 077
$C run --rm -T --no-deps -v /root/age.key:/run/age.key:ro backup \
  sh -c 'rclone cat "$BACKUP_REMOTE/daily/NAME" | age -d -i /run/age.key' > /root/restore.dump

$C exec postgres psql -U simpul -d postgres -c 'ALTER DATABASE simpul RENAME TO simpul_before_restore'
$C exec postgres createdb -U simpul simpul
$C exec -T postgres pg_restore -U simpul -d simpul --exit-on-error --no-owner < /root/restore.dump

$C start api backup
curl -fsS http://127.0.0.1:18080/api/v1/health/ready
```

Then:

1. Run the [reconciliation check](reconciliation-drift.md) and sign in once.
2. `rm /root/restore.dump /root/age.key`
3. `systemctl start simpul-deploy@prod.timer`
4. After a few good days: `$C exec postgres dropdb -U simpul simpul_before_restore`

On a new host, do [deploy](deploy.md) first with the same `CARD_ENC_KEY` and `JWT_SECRET`, but **skip `backup.sh`** there and here: a backup of the empty database would become the newest one. Then follow this from `$C stop api`.
