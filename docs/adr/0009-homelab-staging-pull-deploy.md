# ADR-0009: Homelab with staging, image promotion and pull-based deploy

Date: 2026-12-03. Status: Accepted.

Status note 2026-12-03: implementation deferred to TKT-02D; the host (this homelab or a VPS) is confirmed then (D-54).

## Context
Real users need an always-on API; free PaaS tiers sleep. A friend offers a homelab. The owner wants real-world practice with a staging environment. The repository is public.

## Decision
- Homelab runs two Docker Compose projects, `simpul-staging` and `simpul-prod`, each with its own database and secrets. Cloudflare Tunnel exposes `api-staging.simpul.my.id` and `api.simpul.my.id` without open ports. The PWA is on Cloudflare Pages (`staging` branch and production).
- Merge to `main` builds image `sha-<commit>` and tags it `:staging`; a version tag retags the same digest `:prod` (promotion, never rebuild).
- A deployer on the homelab (systemd timer, every 2 minutes) compares GHCR digests with running containers, pulls and restarts the changed project, checks `/health/ready` and rolls back on failure.
- Nightly `pg_dump` per environment, encrypted with age, uploaded to Cloudflare R2 (14 daily, 8 weekly); restore drill each milestone from M3.
- Staging holds seeded fake data only and is reset weekly.

## Consequences
No inbound access and no self-hosted GitHub runner (fork PRs could run code on it). Uptime depends on the homelab's power and internet; the compose files move to a VPS within an hour if needed. Privacy policy must disclose the privately operated server.

- CI and runtime images used so far (TKT-02): `docker/setup-buildx-action`, `docker/build-push-action`, `gcr.io/distroless/static-debian12:nonroot`, `postgres:16-alpine`; lint images `koalaman/shellcheck` and `rhysd/actionlint` run locally through Docker. TKT-02D adds `docker/login-action`, `docker/metadata-action`, `cloudflare/wrangler-action` and `cloudflare/cloudflared`.

## Alternatives
Render free tier (rejected: sleeps); paid VPS (rejected: cost for now); self-hosted runner push deploy (rejected: public repo risk); manual `make deploy` without staging (rejected in R8).
