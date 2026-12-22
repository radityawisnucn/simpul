# Runbook: move to a VPS

Use it to leave the homelab, or to replace a lost host (spec 15.6). Nothing points at the host's address: the tunnel connects out, so no DNS record changes.

1. Get an x86-64 VPS with Docker and follow steps 1 to 3 of "Set up the host" in [deploy](deploy.md), with a new deploy key and GHCR token; delete the old host's.
2. Recreate `infra/.env.staging` and `infra/.env.prod` from the password manager, with the **same** `CARD_ENC_KEY`, `JWT_SECRET`, `AGE_RECIPIENT`, R2 bucket and tunnel token as before.
3. Old host still alive: stop it first, so nothing is written after the last backup and two tunnels never serve at once.

   ```bash
   systemctl disable --now simpul-deploy@prod.timer simpul-deploy@staging.timer simpul-staging-wipe.timer
   systemctl stop simpul-deploy@prod.service simpul-deploy@staging.service simpul-staging-wipe.service   # runs in progress
   infra/deploy/compose.sh prod stop api cloudflared
   infra/deploy/compose.sh prod exec backup backup.sh
   infra/deploy/compose.sh prod stop
   infra/deploy/compose.sh staging stop
   ```

4. New host: start only the database and the api. No `cloudflared` yet, or users would write to the empty database and lose it at the restore; no `backup`, so the empty database is never uploaded as the newest backup.

   ```bash
   infra/deploy/compose.sh prod up -d --build postgres api
   ```

5. Restore production: [real restore](restore-from-backup.md#real-restore), steps 1 to 3. The timers are not installed yet, so skip the `systemctl` lines.
6. Cutover, once step 5 printed `RESTORED` and `curl -fsS http://127.0.0.1:18080/api/v1/health/ready` answers:

   ```bash
   infra/deploy/compose.sh prod up -d cloudflared
   ```

   Then do step 4 of the real restore (confirm, start `backup`).
7. Staging holds only seed data: start it (`infra/deploy/compose.sh staging up -d --build`) and run the `staging-reset` workflow.
8. Install the timers ([deploy](deploy.md)). Once production is confirmed, wipe the old host's disk; its env files hold every secret.
