# ADR-0077: rclone to upload database backups to R2

Date: 2026-12-22. Status: Accepted (owner approved it in chat on 2026-12-22). Relates to ADR-0009, TKT-02D, D-152, CLAUDE.md ("no new dependency without an ADR").

## Context
ADR-0009 decides a nightly `pg_dump`, encrypted with age and uploaded to Cloudflare R2 (14 daily, 8 weekly), with restore drills. It does not name the uploader. The postgres image that provides `pg_dump` has no tool that can sign an S3 request, list a bucket or delete an object.

## Decision
The backup image (`infra/backup/Dockerfile`) installs `rclone` from the Alpine repository, next to `age`. The scripts call `copyto`, `lsf` and `deletefile`; `restore-drill.sh` and the restore runbook also read with it. R2 is configured only through `RCLONE_CONFIG_R2_*` environment variables set by the compose overlay, so no config file holds keys. rclone stays confined to `infra/backup`: not in the api image, the app or CI.

## Alternatives
- `curl --aws-sigv4`: also a package to add, and listing for retention means parsing S3 XML in shell.
- `aws-cli`: does the job, with a much larger install.
- R2 lifecycle rules for retention: expiry by age would remove every copy if backups stopped unnoticed, the rule lives in a dashboard where no test covers it, and an uploader is still needed.
- An uploader of our own in Go: a new S3 library and a second program to maintain.

## Consequences
- One more third-party binary that holds the R2 keys. The token is limited to the backup bucket, and the dumps are age-encrypted before rclone sees them.
- The package version is whatever the pinned base image's Alpine release serves at build time; the image is built on the host, so a rebuild can pick up a newer one.
- Retention is "keep the newest N", done by the script, so nothing expires while backups are not running.
- Tests stub rclone; the real calls against R2 are first exercised when the host is provisioned.
