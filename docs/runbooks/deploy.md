# Runbook: deploy (staging and production)

One host runs two compose projects, `simpul-staging` and `simpul-prod` (ADR-0009). Nothing connects in: a systemd timer pulls the image and `cloudflared` carries the traffic. Server commands run as root from the checkout in `/opt/simpul`, with `C="infra/deploy/compose.sh staging"` (or `prod`).

## The order

1. Set the repository variable `PUBLISH_IMAGE=true`. The next push to `main` that touches the api or infra publishes `ghcr.io/radityawisnucn/simpul-api:staging` and `:sha-<commit>`. Nothing can be deployed before that.
2. Set up the host and **staging** (below).
3. Verify the build on staging. Set the variable `STAGING_API_URL` (`https://api-staging.simpul.my.id/api/v1`). Check on the host which build runs (the commands are at the top of `.github/workflows/verify-staging.yml`), then run the `verify-staging` workflow with that full commit sha. It tags the image `verified-<commit>`.
4. Push a `v*` tag. It retags the verified image as `:prod`; `:prod` does not exist before that.
5. Set up **production** (below).

## Set up the host (once)

1. A **linux/amd64** host (the image is built for that only) with Docker, the compose plugin, `git`, `curl` and systemd.
2. Give the host read access to the private repository with a deploy key, then clone:

   ```bash
   ssh-keygen -t ed25519 -N '' -f /root/.ssh/simpul_deploy
   cat /root/.ssh/simpul_deploy.pub   # GitHub > repository > Settings > Deploy keys; leave "Allow write access" off
   git clone -c core.sshCommand='ssh -i /root/.ssh/simpul_deploy -o IdentitiesOnly=yes' \
     git@github.com:radityawisnucn/simpul.git /opt/simpul
   ```

   A fine-grained token with only `contents: read` on this repository also works.
3. Log in to GHCR as root, the user the timer runs as. The package is private, so create a GitHub personal access token (classic) with only `read:packages`, then:

   ```bash
   docker login ghcr.io -u <github user> --password-stdin   # paste the token, then Ctrl-D
   ```

   The token is stored in `/root/.docker/config.json`. When it expires the deploy unit fails; log in again.
4. Backup key, **on your own computer, never on the host**: `age-keygen -o simpul-backup.key`. The public key (`age1...`) goes in `AGE_RECIPIENT`, the file in the password manager.
5. Cloudflare: for **each environment**, one tunnel, one R2 bucket and one R2 token limited to that bucket (object read and write). Staging must not be able to read or delete production backups.

## Set up an environment

Do this for staging first, and for production once `:prod` exists (step 4 of the order).

1. Copy `infra/.env.example` to `infra/.env.staging` (or `.env.prod`), `chmod 600` it and fill it in (the file says what each value is). Every secret differs between the two. Keep `POSTGRES_PASSWORD`, `JWT_SECRET` and `CARD_ENC_KEY` in the password manager too: without `CARD_ENC_KEY` a restored database cannot show its card numbers.
2. Point the tunnel's public hostname (`api-staging.simpul.my.id` or `api.simpul.my.id`) to `http://api:8080`.
3. Start it and take the first backup:

   ```bash
   $C up -d --build
   $C exec backup backup.sh
   curl -fsS https://api-staging.simpul.my.id/api/v1/health/ready   # api.simpul.my.id for production
   ```

4. Install the timers:

   ```bash
   cp infra/deploy/*.service infra/deploy/*.timer /etc/systemd/system/
   systemctl daemon-reload
   # staging; the wipe empties the STAGING database Sundays 20:30 UTC, the staging-reset workflow seeds it at 21:00 UTC
   systemctl enable --now simpul-deploy@staging.timer simpul-staging-wipe.timer
   # production, after its own setup
   systemctl enable --now simpul-deploy@prod.timer
   ```

5. Production only: point UptimeRobot at `/api/v1/health/ready`, every 5 minutes (spec 15.6), create your own account, then do the [restore drill](restore-from-backup.md) once.

## How a release arrives

Every 2 minutes `deploy.sh <env>` pulls `ghcr.io/radityawisnucn/simpul-api:<env>`. If it changed, the api restarts on it and `/api/v1/health/ready` must answer within 90 s. If not:

- **The previous image comes back healthy:** the release was at fault. It is remembered in `infra/deploy/state/<env>.failed` and not tried again; a newer image is.
- **The previous image fails too:** the cause is outside the release (database, disk). Nothing is blacklisted, the unit exits with `ROLLBACK FAILED` and the next run tries the release again.

`infra/deploy/state/<env>.ok` holds the last image that answered ready. A run that was interrupted before that check is checked by the next one.

```bash
journalctl -u 'simpul-deploy@prod' --since today     # what was deployed or rolled back
rm infra/deploy/state/prod.failed                    # retry an image that failed for an outside reason
```

A rollback keeps the database as the new image migrated it; migrations are expand-then-contract (spec 15.5), so the old image still works.

## Changing compose files or `.env`

The timer only reacts to a new api image. After `git pull` or an edit of `.env.<env>`:

```bash
$C up -d --build
```

## Go back to an older image by hand

Stop the timer first or it moves forward again within 2 minutes.

```bash
systemctl stop simpul-deploy@prod.timer
docker pull ghcr.io/radityawisnucn/simpul-api:sha-<commit>
docker tag ghcr.io/radityawisnucn/simpul-api:sha-<commit> ghcr.io/radityawisnucn/simpul-api:prod
infra/deploy/compose.sh prod up -d api
```

The lasting fix is a revert on `main` and a new release; then start the timer again.
