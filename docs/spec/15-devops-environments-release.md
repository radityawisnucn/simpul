<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 15. DevOps, Environments, Release

### 15.1 Environments

| Env | Where | Purpose |
| --- | --- | --- |
| local | Docker Compose on the laptop (postgres) + `go run` + `flutter run` (iOS Simulator Safari for the PWA, Chrome, the owner's iPhone over a cable (ADR-0066); no local Android emulator, the APK is tested by the CI Android emulator, D-53) | development |
| test | testcontainers in CI; the api image is smoke-tested with `infra/docker-compose.yml` | automated tests |
| staging | homelab compose project `simpul-staging` (own database, own secrets) at `api-staging.simpul.my.id`; PWA on the Pages `staging` branch at `staging.simpul.my.id`; Android flavor `staging` (applicationId `id.simpul.simpul.staging`, installable next to production) | every merge to main lands here first; manual smoke test and QA automation run here; seeded with fake data only |
| production | homelab compose project `simpul-prod` at `api.simpul.my.id`; PWA on Pages production at `app.simpul.my.id` | real users and demo; only receives images already verified on staging |

Staging and production are not provisioned until TKT-02D (D-54); until then the same compose file runs locally with `make stack-up`.

Rules: staging never holds real user data; it has its own JWT secret, card encryption key, Google OAuth client and Resend sender (`staging@`); a weekly job resets the staging database from the deterministic seed. A banner "STAGING" is shown in the staging app build.

### 15.2 Configuration (API environment variables)

`APP_ENV` (local, staging, prod), `DATABASE_URL`, `HTTP_ADDR` (default `:8080`), `JWT_SECRET` (required in every environment, at least 32 bytes; generate with `openssl rand -base64 48`), `CARD_ENC_KEY` (required in every environment: exactly 32 bytes, base64, generate with `openssl rand -base64 32`; the API refuses to start without it), `GOOGLE_CLIENT_IDS` (comma list: web, android; required outside local, may be empty in local, where Google sign-in then fails with 401), `RESEND_API_KEY` and `MAIL_FROM` (both required outside local, the API refuses to start without them; empty in local, where a file mailer writes each message to `tmp/mail/*.eml` relative to the API working directory instead of sending, see ADR-0016 and `docs/runbooks/resend.md`), `APP_ORIGIN` (exactly `scheme://host[:port]`, required outside local), `COOKIE_DOMAIN`, `FX_SOURCE_URL`, `LOG_LEVEL`, `RATE_LIMITS` (`auth=<n>,user=<n>`, calls per minute, defaults `auth=10,user=120`; a key left out keeps its default; anything else stops the API at start), `TRUSTED_PROXY_CIDRS` and `CLIENT_IP_HEADER`. Backup job: `R2_ENDPOINT`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, `AGE_RECIPIENT`.

Demo start limit (FR-SYS-03): 10 per hour per client IP, fixed in code for v1.0 and not part of `RATE_LIMITS`. The client IP comes from `CLIENT_IP_HEADER` only when the direct peer is inside `TRUSTED_PROXY_CIDRS`: set both or neither. Behind cloudflared use `CLIENT_IP_HEADER=CF-Connecting-IP` and the compose network CIDR in `TRUSTED_PROXY_CIDRS`. If both are empty every visitor shares the proxy IP and the 11th demo start of the hour is refused for everyone.

Google sign-in: the web client ID is also passed to the Flutter build with `--dart-define=GOOGLE_WEB_CLIENT_ID=<web id>` (web uses it as `clientId`; Android uses it as `serverClientId`, so both platforms produce tokens whose audience is the web client). Locally the web client must list `http://localhost:5050` as an authorized JavaScript origin. Setup steps: `docs/runbooks/google-oauth.md`. The iPhone build has a client of its own (type iOS, bundle `id.simpul.simpul`): `--dart-define=GOOGLE_IOS_CLIENT_ID=<ios id>`, the same id without `.apps.googleusercontent.com` as `GOOGLE_IOS_CLIENT` in the untracked `ios/Flutter/Signing.xcconfig` (its URL scheme), and the full id in `GOOGLE_CLIENT_IDS` of the API (ADR-0072).

The refresh cookie is `Secure` in every environment except `APP_ENV=local`, where the API runs over plain http. For local web, the app must call the API through `localhost` (for example `http://localhost:18080/api/v1`), not `127.0.0.1`, so the `SameSite=Strict` cookie is same-site with the web app served on `localhost:5050`.

### 15.3 Pipelines (GitHub Actions, path filters)

Until TKT-02D (D-54) the "on main" and "on version tag" steps below are not wired: the api pipeline builds and smoke-tests the image without pushing it, the mobile pipeline builds the staging APK as a check, and staging-smoke does not exist yet.

| Pipeline | Trigger | Steps |
| --- | --- | --- |
| api | apps/api, packages/contract | golangci-lint, sqlc diff, oapi-codegen diff, go test (unit, integration, concurrency, property), coverage report; on main: build image `sha-<commit>` and tag `:staging`; on version tag: retag the same digest `:prod` |
| mobile | apps/mobile, packages | dart format check, analyze, flutter test; on main: build web (`flutter build web --release --no-web-resources-cdn`, which the CSP assumes) for staging and deploy to the Pages `staging` branch, build APK flavor `staging` as artifact; on version tag: build web for production and deploy to Pages production, build and sign APK flavor `prod` |
| staging-smoke | after staging deploy | wait for the new digest on `api-staging`, run the Newman smoke folder (health, demo, onboarding, one expense); a failure blocks tagging until fixed |
| mobile-integration | nightly, tags | Android emulator, integration_test |
| contract | packages/contract | openapi lint, oasdiff against main |
| security | weekly, PR, main | gitleaks (whole history, `.gitleaks.toml`), govulncheck on `apps/api` (`.github/workflows/security.yml`) |
| qa (M8) | nightly, tags | Newman, Playwright, Maestro, publish reports to Pages |

### 15.4 Git workflow

Trunk-based on `main` with short-lived branches `tkt-XX-short-name`, PRs with the template (linked TKT, FR, TC ids; screenshots for UI), squash merge, Conventional Commits. Tags `vMAJOR.MINOR.PATCH` produce releases.

### 15.5 Database changes

goose migrations are forward-only in production; each migration is tested in CI from an empty database and from the previous release's schema with seed data. Destructive changes happen in two releases (expand, then contract).

### 15.6 Observability and operations

Structured JSON logs (slog) with requestId; `/health/ready` checked by UptimeRobot every 5 minutes with email alert; reconciliation result logged daily (info `reconciliation clean`, or one error record `reconciliation drift` per broken invariant); FX job failures logged. Runbook (`docs/runbooks/`): server unreachable (check tunnel, compose), database full, FX stale, reconciliation drift, restore from backup, move to a VPS.

### 15.7 Release

- **Android:** keystore kept outside the repo (password in a password manager); CI signs the APK on tag; GitHub Release with APK, SHA-256 checksum and changelog; install guide covers "install unknown apps".
- **PWA:** every main build deploys to the staging branch on Cloudflare Pages; version tags deploy to production; each deploy stamps the build (`flutter build web --build-number=<commit count>`, ADR-0027); Flutter generates no service worker, so the page asks for `version.json` (never cached) when it becomes visible and every 30 minutes, and shows "New version available, reload" when it changed.
- **Domain:** buy `simpul.my.id` (or the nearest available) in TKT-02D (D-54), because the tunnel, cookies and email sender need it.
- **Google Sign-In setup (M2):** Google Cloud project, OAuth consent screen (external, testing → production), web client ID for `app.simpul.my.id`, Android client ID with the release keystore SHA-1.
