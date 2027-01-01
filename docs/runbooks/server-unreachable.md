# Runbook: server unreachable

Signal: UptimeRobot mail for `https://api.simpul.my.id/api/v1/health/ready`, or the app shows network errors. Ready means the api is up **and** reaches the database. Commands run on the host in `/opt/simpul`, with `C="infra/deploy/compose.sh prod"` (or `staging`).

1. Can you log in to the host? If not: power and internet at the homelab, or the VPS console. Containers start again by themselves after a reboot. If the host is lost, [move to a new one](move-to-vps.md).
2. Is the api fine locally? (prod listens on 18080, staging on 18081, see `API_HOST_PORT`.)

   ```bash
   $C ps
   curl -fsS http://127.0.0.1:18080/api/v1/health/ready
   ```

3. **Local answers, public does not:** the tunnel.

   ```bash
   $C logs --tail 50 cloudflared
   $C restart cloudflared
   ```

   Then check the tunnel and its public hostname (`http://api:8080`) in the Cloudflare dashboard.
4. **Local does not answer:**

   ```bash
   $C logs --tail 100 api
   $C logs --tail 50 postgres
   df -h /var/lib/docker
   ```

   - `config: ...` in the api log: a value in `.env.<env>` is missing or wrong; fix it, `$C up -d`.
   - Disk full: [database full](database-full.md).
   - postgres not healthy: `$C restart postgres`, then read its log again.
   - Broke right after a release: `journalctl -u simpul-deploy@prod`; see "Go back to an older image by hand" in [deploy](deploy.md). `ROLLBACK FAILED` there means both images failed, so look at the database and disk first; nothing is blacklisted and the deploy retries by itself.
5. After it is back, run the [reconciliation check](reconciliation-drift.md) if the host or database stopped uncleanly.
