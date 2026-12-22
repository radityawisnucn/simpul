# Runbook: deploy (staging and production)

One host runs two compose projects, `simpul-staging` and `simpul-prod` (ADR-0009). Nothing connects in: a systemd timer pulls the image and `cloudflared` carries the traffic. All commands run as root from the checkout in `/opt/simpul`, with `C="infra/deploy/compose.sh prod"` (or `staging`).

## Set up a host (once)

1. A **linux/amd64** host (the image is built for that only) with Docker, the compose plugin, `git`, `curl` and systemd.
2. `git clone https://github.com/radityawisnucn/simpul /opt/simpul`
3. Log in to GHCR as root, the user the timer runs as. The package is private, so create a GitHub personal access token (classic) with only `read:packages`, then:

   ```bash
   docker login ghcr.io -u <github user> --password-stdin   # paste the token, then Ctrl-D
   ```

   The token is stored in `/root/.docker/config.json`. When it expires the deploy unit fails; log in again.
4. Copy `infra/.env.example` to `infra/.env.staging` and `infra/.env.prod`, `chmod 600` both and fill them in (the file says what each value is). Every secret differs between the two. Keep `POSTGRES_PASSWORD`, `JWT_SECRET` and `CARD_ENC_KEY` in the password manager too: without `CARD_ENC_KEY` a restored database cannot show its card numbers.
5. Backup key, on your own computer, not the host: `age-keygen -o simpul-backup.key`. Put the public key (`age1...`) in `AGE_RECIPIENT`, the file in the password manager.
6. Cloudflare: one tunnel per environment, its token in `TUNNEL_TOKEN`, public hostname `api.simpul.my.id` (staging: `api-staging.simpul.my.id`) pointing to `http://api:8080`. One R2 bucket with a token limited to it.
7. Start each environment, then take the first backup:

   ```bash
   $C up -d --build
   $C exec backup backup.sh
   curl -fsS https://api.simpul.my.id/api/v1/health/ready
   ```

8. Install the timers. The last one empties the **staging** database every Sunday 20:30 UTC; the `staging-reset` workflow seeds it at 21:00 UTC.

   ```bash
   cp infra/deploy/*.service infra/deploy/*.timer /etc/systemd/system/
   systemctl daemon-reload
   systemctl enable --now simpul-deploy@staging.timer simpul-deploy@prod.timer simpul-staging-wipe.timer
   ```

9. Point UptimeRobot at `/api/v1/health/ready` of production, every 5 minutes (spec 15.6). Do the [restore drill](restore-from-backup.md) once.

## How a release arrives

Every 2 minutes `deploy.sh <env>` pulls `ghcr.io/radityawisnucn/simpul-api:<env>`. If it changed, the api restarts on it and `/api/v1/health/ready` must answer within 90 s. If not, the previous image comes back and the new one is remembered in `infra/deploy/state/<env>.failed`, so it is not tried again. A newer image is.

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
$C up -d api
```

The lasting fix is a revert on `main` and a new release; then start the timer again.
