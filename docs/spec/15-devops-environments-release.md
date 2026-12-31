<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 15. DevOps, Environments, Release

### 15.1 Environments

| Env | Where | Purpose |
| --- | --- | --- |
| local | Docker Compose on the laptop (postgres) + `go run` + `flutter run` (iOS Simulator Safari for the PWA, Chrome, the owner's iPhone over a cable (ADR-0066); no local Android emulator, the APK is tested by the CI Android emulator, D-53) | development |
| test | testcontainers in CI; the api image is smoke-tested with `infra/docker-compose.yml`, and the backup, restore drill, deployer and rollback are tested with local images | automated tests |
| staging | compose project `simpul-staging` on the host (own database, own secrets) at `api-staging.simpul.my.id`; PWA on the Pages `staging` branch at `staging.simpul.my.id`; Android flavor `staging` (applicationId `id.simpul.simpul.staging`, installable next to production) | every merge to main lands here first; manual smoke test and QA automation run here; seeded with fake data only |
| production | compose project `simpul-prod` on the same host at `api.simpul.my.id`; PWA on Pages production at `app.simpul.my.id` | real users and demo; only receives images already verified on staging |

Staging and production are not provisioned yet (D-54; host homelab or VPS); until then the same compose file runs locally with `make stack-up`.

The hosted projects are `infra/docker-compose.yml` plus the overlay `infra/docker-compose.deploy.yml` (adds `cloudflared` and `backup`), run through `infra/deploy/compose.sh <staging|prod>` with `infra/.env.<environment>`. Nothing opens a public port: the api listens on `127.0.0.1` (`API_HOST_PORT`, production 18080, staging 18081) and traffic arrives through the Cloudflare Tunnel. Setup, deploy, rollback and restore steps are in `docs/runbooks/`.

Rules: staging never holds real user data; it has its own JWT secret, card encryption key, Google OAuth client and Resend sender (`staging@`). A banner "STAGING" is shown in the staging app build (`APP_ENV=staging` or the Android flavor `staging`).

The weekly staging reset has two halves, because GitHub has no way into the host (ADR-0009):

1. Sunday 20:30 UTC, on the host: `simpul-staging-wipe.timer` runs `scripts/staging/wipe.sh`, which empties the staging database (it refuses a project whose api is not `APP_ENV=staging`, and leaves the api stopped if no database could be created; running it again recovers).
2. Sunday 21:00 UTC, in GitHub: the `staging-reset` workflow runs `scripts/staging/seed.mjs`, which rebuilds the fixed seed workspace through the public API, so every amount goes through the ledger. It only talks to `https://api-staging.simpul.my.id` or localhost, runs from `main`, tries three times and fails if a setting is missing (it is skipped only while neither `PUBLISH_IMAGE` nor `STAGING_API_URL` is set).

The reset never runs beside a staging deploy, its smoke test or `verify-staging`: they share the concurrency group `staging`. GitHub keeps only one job waiting for a group, so a waiting job can show as cancelled; re-run it. The host timer is outside GitHub, so each of these also sleeps from 20:20 to 20:35 UTC on Sundays.

### 15.2 Configuration (API environment variables)

`APP_ENV` (local, staging, prod), `DATABASE_URL`, `HTTP_ADDR` (default `:8080`), `JWT_SECRET` (required in every environment, at least 32 bytes; generate with `openssl rand -base64 48`), `CARD_ENC_KEY` (required in every environment: exactly 32 bytes, base64, generate with `openssl rand -base64 32`; the API refuses to start without it), `GOOGLE_CLIENT_IDS` (comma list: web, android; required outside local, may be empty in local, where Google sign-in then fails with 401), `RESEND_API_KEY` and `MAIL_FROM` (both required outside local, the API refuses to start without them; empty in local, where a file mailer writes each message to `tmp/mail/*.eml` relative to the API working directory instead of sending, see ADR-0016 and `docs/runbooks/resend.md`), `APP_ORIGIN` (exactly `scheme://host[:port]`, required outside local), `COOKIE_DOMAIN`, `FX_SOURCE_URL`, `LOG_LEVEL`, `RATE_LIMITS` (`auth=<n>,user=<n>`, calls per minute, defaults `auth=10,user=120`; a key left out keeps its default; anything else stops the API at start), `TRUSTED_PROXY_CIDRS` and `CLIENT_IP_HEADER`. 
Hosted environments only, in `infra/.env.<environment>` (see `infra/.env.example`):

- `API_HOST_PORT`: local port of the api, different for staging and production.
- `COMPOSE_SUBNET`: subnet of the compose network, different for staging and production. The overlay passes it as `TRUSTED_PROXY_CIDRS` and sets `CLIENT_IP_HEADER=CF-Connecting-IP`; `compose.sh` sets `APP_ENV`, `API_IMAGE` and `API_TAG`.
- `TUNNEL_TOKEN`: token of this environment's Cloudflare Tunnel.
- Backup: `R2_ENDPOINT`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, `R2_BUCKET` (set per environment; objects go under `<bucket>/<staging|prod>/`) and `AGE_RECIPIENT` (age public key; the private key never goes on the server).

GitHub repository settings, all unset until hosting exists (each job that needs a missing one is skipped):

- Variables: `PUBLISH_IMAGE` (`true` turns on the GHCR push and promotion), `STAGING_API_URL` and `PROD_API_URL` (`https://<host>/api/v1`), and optionally `STAGING_GOOGLE_WEB_CLIENT_ID`, `PROD_GOOGLE_WEB_CLIENT_ID`, `CF_PAGES_PROJECT` (default `simpul`).
- Secrets: `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID`, and `STAGING_SEED_PASSWORD` in the environment `staging`.
- Environments `staging` and `staging-verify`: give both a deployment branch rule that allows only `main` (and `staging-verify` required reviewers where the plan allows). A workflow dispatched from a branch runs that branch's file, so only the environment rule, not a condition in the file, keeps the secret and the tag from it.

Demo start limit (FR-SYS-03): 10 per hour per client IP, fixed in code for v1.0 and not part of `RATE_LIMITS`. The client IP comes from `CLIENT_IP_HEADER` only when the direct peer is inside `TRUSTED_PROXY_CIDRS`: set both or neither. Behind cloudflared use `CLIENT_IP_HEADER=CF-Connecting-IP` and the compose network CIDR in `TRUSTED_PROXY_CIDRS`. If both are empty every visitor shares the proxy IP and the 11th demo start of the hour is refused for everyone.

Google sign-in: the web client ID is also passed to the Flutter build with `--dart-define=GOOGLE_WEB_CLIENT_ID=<web id>` (web uses it as `clientId`; Android uses it as `serverClientId`, so both platforms produce tokens whose audience is the web client). Locally the web client must list `http://localhost:5050` as an authorized JavaScript origin. Setup steps: `docs/runbooks/google-oauth.md`. The iPhone build has a client of its own (type iOS, bundle `id.simpul.simpul`): `--dart-define=GOOGLE_IOS_CLIENT_ID=<ios id>`, the same id without `.apps.googleusercontent.com` as `GOOGLE_IOS_CLIENT` in the untracked `ios/Flutter/Signing.xcconfig` (its URL scheme), and the full id in `GOOGLE_CLIENT_IDS` of the API (ADR-0072).

The refresh cookie is `Secure` in every environment except `APP_ENV=local`, where the API runs over plain http. For local web, the app must call the API through `localhost` (for example `http://localhost:18080/api/v1`), not `127.0.0.1`, so the `SameSite=Strict` cookie is same-site with the web app served on `localhost:5050`.

### 15.3 Pipelines (GitHub Actions, path filters)

The deploy steps are wired but stay off until the repository variables and secrets of 15.2 exist.

| Pipeline | Trigger | Steps |
| --- | --- | --- |
| api | apps/api, packages/contract, infra, scripts, tests/smoke, workflows | go mod tidy, sqlc and oapi-codegen diff, golangci-lint, go test with coverage gate; then actionlint (pinned image), image build, compose smoke test, backup and restore drill test, deployer and rollback test, shellcheck. Release guard and staging script tests. On main with `PUBLISH_IMAGE=true`: `staging-deploy` pushes that tested image to GHCR as `sha-<commit>` and `:staging` |
| staging-deploy, smoke job | after the push, with `STAGING_API_URL` | wait 240 s for the host's deployer, then `scripts/staging/smoke.sh`: `/api/v1/health/ready` and the Newman collection `tests/smoke/` (health, demo, onboarding, one expense). An early warning only: the health check reports no version, so it cannot prove which build answered |
| verify-staging | manual, with a commit sha and the running image id | a person reads the image id on the host (`docker inspect` of the staging api container); the workflow runs the smoke test, refuses an id that is not that commit's build or a commit that is no longer `:staging`, then tags the image `verified-<commit>`. It cannot see the host, so it trusts the typed id |
| release (jobs of api) | version tag, with `PUBLISH_IMAGE=true` | refuse a tag that is not on `main` or not the newest `v*` tag there (releases also run one at a time); retag a `verified-` image whose `apps/api` equals the tag's as `:prod` (same digest, never rebuilt), and only after that succeeds run the mobile pipeline, which deploys the production web app. If the web deploy fails, the API is already on the new release: fix the cause and re-run the failed jobs of that run |
| mobile | apps/mobile, packages, and from the release | dart format check, analyze, flutter test, build web (`flutter build web --release --no-web-resources-cdn --build-number=<commit count>`, which the CSP assumes) and deploy to the Pages `staging` branch on main or to Pages production on a release; build APK flavor `staging`, kept as an artifact on main when `STAGING_API_URL` is set (debug-signed). Signing the `prod` APK on a tag comes with TKT-25 |
| staging-reset | Sunday 21:00 UTC, manual | rebuild the seed workspace (15.1) |
| mobile-integration | nightly, tags | Android emulator, integration_test |
| contract | packages/contract | openapi lint, oasdiff against main |
| security | weekly, PR, main | gitleaks (whole history, `.gitleaks.toml`), govulncheck on `apps/api` (`.github/workflows/security.yml`) |
| qa (M8) | nightly, tags | Newman, Playwright, Maestro, publish reports to Pages |

### 15.4 Git workflow

Trunk-based on `main` with short-lived branches `tkt-XX-short-name`, PRs with the template (linked TKT, FR, TC ids; screenshots for UI), squash merge, Conventional Commits. Tags `vMAJOR.MINOR.PATCH` produce releases.

### 15.5 Database changes

goose migrations are forward-only in production; each migration is tested in CI from an empty database and from the previous release's schema with seed data. Destructive changes happen in two releases (expand, then contract).

### 15.6 Observability and operations

Structured JSON logs (slog) with requestId; `/api/v1/health/ready` checked by UptimeRobot every 5 minutes with email alert; reconciliation result logged daily (info `reconciliation clean`, or one error record `reconciliation drift` per broken invariant); FX job failures logged. Runbook (`docs/runbooks/`): server unreachable (check tunnel, compose), database full, FX stale, reconciliation drift, restore from backup, move to a VPS.

Backups: the `backup` service dumps each database nightly, encrypts it with age and uploads it to R2 with rclone (ADR-0077), keeping 14 daily and 8 weekly copies; the restore drill (`docs/runbooks/restore-from-backup.md`) runs each milestone.

Deploys: a systemd timer on the host pulls `:staging` or `:prod` every 2 minutes; if the image changed it restarts the api, waits up to 90 s for `/api/v1/health/ready` and otherwise goes back to the previous image.

### 15.7 Release

- **Android:** keystore kept outside the repo (password in a password manager); CI signs the APK on tag; GitHub Release with APK, SHA-256 checksum and changelog; install guide covers "install unknown apps".
- **PWA:** every main build deploys to the staging branch on Cloudflare Pages; version tags deploy to production; each deploy stamps the build (`flutter build web --build-number=<commit count>`, ADR-0027); Flutter generates no service worker, so the page asks for `version.json` (never cached) when it becomes visible and every 30 minutes, and shows "New version available, reload" when it changed.
- **Domain:** buy `simpul.my.id` (or the nearest available) in TKT-02D (D-54), because the tunnel, cookies and email sender need it.
- **Google Sign-In setup (M2):** Google Cloud project, OAuth consent screen (external, testing → production), web client ID for `app.simpul.my.id`, Android client ID with the release keystore SHA-1.
