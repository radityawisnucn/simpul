# TKT-24 Hardening Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use subagent-driven-development (recommended) or executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Close the security and operations gaps of spec 11 and FR-SYS-03/06: rate limits on auth and per user, response headers, CORS for local development, a CSP for the PWA host, log hygiene, a daily reconciliation job with `POST /admin/reconcile`, stricter depguard rules, and gitleaks plus govulncheck in CI.

**Architecture:** Everything is small middleware or configuration around existing code. Limiters reuse `platform.RateLimiter` (in memory, one instance, as the demo limiter already does). The reconcile job reuses `ledger.Reconcile` through `platform.Every`. The admin endpoint follows the `x-requires-onboarded` pattern with a new `x-requires-admin` contract extension.

**Tech Stack:** Go (gin, oapi-codegen strict server, pgx, sqlc), golangci-lint (depguard), GitHub Actions, Cloudflare Pages `_headers`.

**Spec:** `docs/spec/11-security-and-privacy.md` (11.4), `docs/spec/02-requirements.md` (FR-SYS-03, FR-SYS-06), `docs/spec/08-data-schema.md` (8.4), `docs/spec/15-devops-environments-release.md` (15.2, 15.3, 15.6), `docs/spec/16-delivery-plan-tickets-risks.md` (TKT-24), `docs/spec/14-qa-strategy.md` (TC-API-039).

## Global Constraints

- No new Go dependency, no ORM (CLAUDE.md). govulncheck runs through `go run ...@version` in CI, not as a module dependency.
- Contract first: edit `packages/contract/openapi.yaml`, then `make generate`. Never edit generated code or `docs/SIMPUL-SPEC-v1.0.md` by hand (`make spec`).
- Numbers: decision `D-87` (D-79 to D-86 are taken); no migration is needed, so `00013` stays free. Write both in the PR description when it is opened (not opened now).
- Rate limits (FR-SYS-03): auth 10 per minute per IP, OTP request 3 per hour per email (already enforced in `internal/auth/reset.go`), demo 10 per hour per IP (fixed in code), other endpoints 120 per minute per user. Refused calls answer 429 `RATE_LIMITED` with `Retry-After`.
- Headers on the API (11.4): `Strict-Transport-Security`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: no-referrer`, `Cache-Control: no-store` on authenticated responses.
- CORS (11.4): `APP_ORIGIN`, and `http://localhost:*` in development only, with credentials; never a wildcard.
- Never log emails, tokens, OTPs, card numbers or passwords (CLAUDE.md).
- Do not touch files of unmerged PRs #35, #36, #38 beyond the one-line conflict points (`errors.go` switch, `openapi.yaml` tags, spec 16 row, HANDOFF table). Commit small and often; run `make sync-main` before finishing.
- Go comments stay specific; `humanizer` and `caveman` stay off for code.

## Review Focus

- A forged `X-Forwarded-For` or `CF-Connecting-IP` from an untrusted peer must not buy a fresh bucket on `/auth/login` (a client must not evade the limit). Test in Task 3.
- One IPv6 client can rotate addresses inside its /64 at will, so all of them must share one bucket. Test in Task 1.
- Exhausting the per-user limit of user A must not affect user B, and a request with an invalid token must not consume anyone's budget. Test in Task 3.
- `OPTIONS` preflights, `/health/*` (UptimeRobot every 5 minutes from one IP) and `/auth/refresh` must never be rate limited. Test in Task 3.
- A regular or demo user calling `POST /admin/reconcile` gets 403 `FORBIDDEN`, no token gets 401, and a database with drift still answers 200 with the violations. Test in Task 7.

---

### Task 1: IPv6 /64 limiter key

**Files:**
- Modify: `apps/api/internal/platform/ratelimit.go`
- Modify: `apps/api/internal/httpapi/ratelimit.go` (demo limiter uses the key)
- Test: `apps/api/internal/platform/ratelimit_test.go`, `apps/api/internal/httpapi/demo_ratelimit_test.go`

**Interfaces:**
- Produces: `func LimitKey(ip string) string` in `platform`: an IPv4 or IPv4-mapped address is returned unchanged in canonical form, an IPv6 address becomes its /64 prefix as `"<prefix>/64"`, an unparsable string is returned unchanged.

- [ ] **Step 1: Write the failing tests**
  - `TestLimitKey_IPv6SharesOneBucketPerSlash64`: `LimitKey("2001:db8:1:2::1") == LimitKey("2001:db8:1:2:ffff::9")` and differs from `LimitKey("2001:db8:1:3::1")`.
  - `TestLimitKey_IPv4Unchanged`: `LimitKey("203.0.113.5") == "203.0.113.5"`, `LimitKey("::ffff:203.0.113.5") == "203.0.113.5"`, `LimitKey("not-an-ip") == "not-an-ip"`.
  - In `demo_ratelimit_test.go`: `TestDemoRateLimit_IPv6AddressesInOne64ShareTheLimit`: ten starts from different addresses of one /64 pass, the 11th is 429.
- [ ] **Step 2: Run** `go test ./internal/platform ./internal/httpapi -run 'LimitKey|IPv6' -count=1`. Expected: FAIL (`LimitKey` undefined).
- [ ] **Step 3: Implement `LimitKey`** with `net/netip` (`Addr.Unmap`, `netip.PrefixFrom(addr, 64).Masked()`), and call it in `demoRateLimit` before `l.Allow`.
- [ ] **Step 4: Run** the same command. Expected: PASS.
- [ ] **Step 5: Commit** `feat(api): limit IPv6 clients per /64 (TKT-24)`

### Task 2: `RATE_LIMITS` configuration

**Files:**
- Modify: `apps/api/internal/config/config.go`
- Test: `apps/api/internal/config/config_test.go`
- Modify: `.env.example`, `infra/.env.example` only if they list optional variables (mention the default as a comment).

**Interfaces:**
- Produces: `Config.AuthPerMinute int` and `Config.UserPerMinute int`. `RATE_LIMITS` is a comma list of `auth=<n>` and `user=<n>` (calls per minute); empty means `auth=10,user=120`.

- [ ] **Step 1: Write the failing tests** `TestLoad_RateLimitsDefaults` (10 and 120), `TestLoad_RateLimitsOverride` (`"auth=5,user=60"` gives 5 and 60; only `"user=60"` keeps auth 10), `TestLoad_RateLimitsRejectsBadValues` (`"auth=0"`, `"auth=x"`, `"foo=3"`, `"auth"` each return an error that names `RATE_LIMITS`).
- [ ] **Step 2: Run** `go test ./internal/config -run RateLimits -count=1`. Expected: FAIL.
- [ ] **Step 3: Implement** the parser inside `Load` (a small unexported `parseRateLimits(string) (auth, user int, err error)`).
- [ ] **Step 4: Run** the same command. Expected: PASS.
- [ ] **Step 5: Commit** `feat(api): RATE_LIMITS config for auth and per-user limits (TKT-24)`

### Task 3: Auth and per-user rate limits

**Files:**
- Modify: `apps/api/internal/httpapi/ratelimit.go`, `apps/api/internal/httpapi/router.go` (Deps and middleware list), `apps/api/cmd/api/main.go` (`deps.AuthLimiter`, `deps.UserLimiter`, one line each, alphabetical)
- Test: `apps/api/internal/httpapi/ratelimit_http_test.go` (new)

**Interfaces:**
- Consumes: `platform.LimitKey`, `platform.NewRateLimiter`, `Config.AuthPerMinute`, `Config.UserPerMinute`, `userIDFrom`.
- Produces: `Deps.AuthLimiter *platform.RateLimiter` (per client IP) and `Deps.UserLimiter *platform.RateLimiter` (per user id); `func authRateLimit(l *platform.RateLimiter) MiddlewareFunc` and `func userRateLimit(l *platform.RateLimiter) MiddlewareFunc`. nil limiter disables each.
- Scope of `authRateLimit`: `POST` on `/auth/register`, `/auth/login`, `/auth/google`, `/auth/password/forgot`, `/auth/password/reset`. Not `/auth/refresh`, `/auth/logout` (session upkeep with a high-entropy token), `/auth/demo` (own limit), `/auth/password/change` (bearer, covered by the user limit).
- Scope of `userRateLimit`: every route in `bearerRoutes()`; it runs after `requireUser`, so only a valid token consumes budget.

- [ ] **Step 1: Write the failing tests** (TC-API-039) against a router with stub services and a fake clock:
  - `TestAuthRateLimit_11thLoginIs429WithRetryAfter`: ten logins from one IP pass, the 11th is 429 `RATE_LIMITED`, `Retry-After` is a positive integer; after the window the call passes.
  - `TestAuthRateLimit_ForgedForwardHeaderFromUntrustedPeerDoesNotBuyABucket`: ten logins with a different `X-Forwarded-For` and `CF-Connecting-IP` each, same socket peer: the 11th is 429. (Review Focus 1.)
  - `TestAuthRateLimit_DoesNotLimitRefreshHealthOrPreflight`: 30 calls each of `POST /auth/refresh`, `GET /health/live` and `OPTIONS /auth/login` with the app origin never answer 429. (Review Focus 4.)
  - `TestUserRateLimit_121stCallIs429OnlyForThatUser`: user A makes 120 `GET /me`-style calls, the 121st is 429 and user B's first call is 200. (Review Focus 3.)
  - `TestUserRateLimit_InvalidTokenDoesNotConsumeBudget`: 200 calls with a bad token answer 401, then the real user's first call is 200.
- [ ] **Step 2: Run** `go test ./internal/httpapi -run 'AuthRateLimit|UserRateLimit' -count=1`. Expected: FAIL (middlewares missing).
- [ ] **Step 3: Implement** both middlewares in `ratelimit.go` with the same 429 body and `Retry-After` shape as `demoRateLimit` (factor the shared refusal into one unexported `refuse(c, retryAfter, detail)`), register them in `NewRouter` as `webCookieGuard, demoRateLimit, authRateLimit, requireUser, userRateLimit, requireOnboarded`, and wire the limiters in `main.go` from `cfg`.
- [ ] **Step 4: Run** the same command plus `go test ./internal/httpapi -count=1`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(api): rate limit auth routes per IP and every bearer route per user (TKT-24)`

### Task 4: Security headers and no-store

**Files:**
- Create: `apps/api/internal/platform/headers.go`
- Modify: `apps/api/internal/httpapi/router.go` (add to `r.Use`; `Deps` gets nothing new, HSTS follows `deps.CookieSecure`), `apps/api/internal/httpapi/authmw.go` (`requireUser` sets `Cache-Control: no-store` on bearer routes)
- Test: `apps/api/internal/platform/headers_test.go`, `apps/api/internal/httpapi/headers_http_test.go`

**Interfaces:**
- Produces: `func SecureHeaders(hsts bool) gin.HandlerFunc` setting `X-Content-Type-Options: nosniff`, `Referrer-Policy: no-referrer`, and when `hsts` is true `Strict-Transport-Security: max-age=31536000; includeSubDomains`.

- [ ] **Step 1: Write the failing tests:** `TestSecureHeaders_SetOnEveryResponseIncludingNotFound` (404 route, 405 route, health), `TestSecureHeaders_HSTSOnlyWhenEnabled`, `TestBearerRoutes_AreNoStoreEvenWhen401` (a bearer route without a token carries `Cache-Control: no-store`), `TestPublicRoutes_AreNotForcedNoStore` (`/health/live`, `/onboarding/catalog` stay without it so the catalog can be cached).
- [ ] **Step 2: Run** `go test ./internal/platform ./internal/httpapi -run 'SecureHeaders|NoStore' -count=1`. Expected: FAIL.
- [ ] **Step 3: Implement** `SecureHeaders`, register it first in `r.Use`, and set the no-store header at the top of `requireUser` for matched bearer routes (before the token check).
- [ ] **Step 4: Run** the same command. Expected: PASS.
- [ ] **Step 5: Commit** `feat(api): security headers and no-store on authenticated responses (TKT-24)`

### Task 5: CORS for local development

**Files:**
- Modify: `apps/api/internal/platform/cors.go`, `apps/api/internal/httpapi/router.go` (`Deps.AllowLocalOrigins bool`), `apps/api/cmd/api/main.go` (`AllowLocalOrigins: cfg.AppEnv == "local"` inside the `Deps` literal)
- Test: `apps/api/internal/platform/platform_test.go` (where the CORS tests live; extend it)

**Interfaces:**
- Produces: `func CORS(origin string, allowLocal bool) gin.HandlerFunc`. With `allowLocal`, an `Origin` of the form `http://localhost:<digits>` is echoed (never `*`) with credentials, in addition to `origin`.

- [ ] **Step 1: Write the failing tests:** `TestCORS_LocalhostAnyPortAllowedOnlyInLocal` (`http://localhost:3000` echoed when allowed, no headers when not), `TestCORS_RejectsLookalikeLocalOrigins` (`http://localhost.evil.com`, `http://localhost:80@evil.com`, `https://localhost:3000`, `http://localhost:` get no headers even when allowed), `TestCORS_NeverWildcard`.
- [ ] **Step 2: Run** `go test ./internal/platform -run CORS -count=1`. Expected: FAIL (signature).
- [ ] **Step 3: Implement** with a strict match: `strings.CutPrefix(o, "http://localhost:")` and the remainder is 1 to 5 ASCII digits; update the call in `NewRouter` and the existing tests' call sites.
- [ ] **Step 4: Run** `go test ./internal/platform ./internal/httpapi -count=1`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(api): allow localhost origins in local CORS only (TKT-24)`

### Task 6: Log hygiene

**Files:**
- Modify: `apps/api/internal/httpapi/problem.go` (`validationError`), `apps/api/internal/httpapi/router.go` (`recovery`)
- Test: `apps/api/internal/httpapi/log_hygiene_test.go` (new)

**Interfaces:**
- Consumes: the auth test environment from `auth_test.go` (real database), a JSON logger writing to a buffer at debug level.

- [ ] **Step 1: Write the failing tests** with sentinel values `leak.sentinel@example.com`, `S3ntinelPassw0rd!`, `654321`, `Bearer sentinel-token`, and assert none appears in the captured log after:
  - `TestLogs_RegisterLoginForgotResetNeverContainSecrets`: register, wrong-password login, forgot, reset with a wrong OTP, a malformed JSON body whose field holds the sentinel email, a query string `?email=<sentinel>` on a GET.
  - `TestLogs_PanicValueIsNotLogged`: a stub service panics with the sentinel email; the response is 500 `INTERNAL` and the log has the message `panic` and the panic's Go type, not its text.
  - `TestLogs_AccessLogHasNoQueryOrHeaders`: keep the existing contract (method, path, status, duration, requestId only).
- [ ] **Step 2: Run** `go test ./internal/httpapi -run Logs -count=1`. Expected: FAIL where `validationError` logs `err` or `recovery` logs the panic value. If nothing fails, the test stays as a regression guard and the log lines are not changed.
- [ ] **Step 3: Implement** the fixes only for what failed: log `"errType", fmt.Sprintf("%T", err)` in `validationError`; log `"panicType", fmt.Sprintf("%T", rec)` in `recovery`.
- [ ] **Step 4: Run** the same command. Expected: PASS.
- [ ] **Step 5: Commit** `fix(api): keep request and panic text out of the logs (TKT-24)`

### Task 7: Daily reconciliation job and `POST /admin/reconcile`

**Files:**
- Modify: `apps/api/internal/ledger/reconcile.go`, `apps/api/cmd/api/main.go` (job and `deps.Reconciler = ledgerSvc`), `apps/api/internal/httpapi/router.go` (`Deps.Reconciler`, `requireAdmin` in the middleware list), `apps/api/internal/httpapi/authmw.go` (`adminRoutes`, `requireAdmin`), `packages/contract/openapi.yaml` (path, tag `admin`, schema `ReconcileResult`, `x-requires-admin: true`), new `apps/api/internal/httpapi/admin.go`
- Generated by `make generate`: `apps/api/internal/httpapi/api.gen.go`, `packages/api_client_dart/`
- Test: `apps/api/internal/ledger/ledger_test.go`, `apps/api/internal/httpapi/admin_http_test.go` (new)

**Interfaces:**
- Produces in `ledger`: `func LogReconcile(ctx context.Context, db store.DBTX, log *slog.Logger) error` (runs `Reconcile`; per broken invariant logs at error level `"reconciliation drift"` with `"invariant"`, `"count"`, `"ids"`; an error from the queries is returned; clean logs at info `"reconciliation clean"`), and `func (s *Service) Reconcile(ctx context.Context) (map[string][]string, error)`.
- Produces in `httpapi`: `type Reconciler interface { Reconcile(context.Context) (map[string][]string, error) }`, `Deps.Reconciler`, `func requireAdmin(users AuthService, log *slog.Logger) MiddlewareFunc` (403 `FORBIDDEN` unless `Me().Role == "ADMIN"`), response `ReconcileResult{ok bool, violations map[string][]string}`.
- The job: `platform.Every(jobCtx, 24*time.Hour, jitter, log, "reconcile", ...)`, started in `main.go` next to the other jobs.

- [ ] **Step 1: Write the failing tests**
  - `TestLogReconcile_LogsDriftAtErrorLevel` (ledger): corrupt a balance the way `TestReconcile_ReportsABrokenBalance` does, capture the logger, assert one error record `reconciliation drift` with `invariant=INV-1` and the account id, and that the call returns nil.
  - `TestLogReconcile_CleanDatabaseLogsInfoOnly`.
  - `TestAdminReconcile_Roles` (httpapi, real DB): no token 401, USER 403 `FORBIDDEN`, DEMO 403, ADMIN (role set by SQL, as the spec says) 200 `{"ok":true,"violations":{}}`. (Review Focus 5.)
  - `TestAdminReconcile_ReportsDriftWith200`: corrupt a balance, ADMIN gets `ok:false` and `violations["INV-1"]` holding the account id.
- [ ] **Step 2: Run** `go test ./internal/ledger ./internal/httpapi -run 'LogReconcile|AdminReconcile' -count=1`. Expected: FAIL.
- [ ] **Step 3: Implement** the contract change first, run `make generate` from the repo root, then the ledger functions, `requireAdmin` (copy the shape of `requireOnboarded`, extension `x-requires-admin`), the handler `PostAdminReconcile` in `admin.go`, and the job.
- [ ] **Step 4: Run** `go test ./internal/ledger ./internal/httpapi -count=1` and `make contract-lint`. Expected: PASS.
- [ ] **Step 5: Commit** in two commits: `feat(api): daily reconciliation job logs drift (TKT-24)` and `feat(api): POST /admin/reconcile for ADMIN users (TKT-24)` (contract and generated files go with the second).

### Task 8: depguard layer rules

**Files:**
- Modify: `apps/api/.golangci.yml`

- [ ] **Step 1: Prove the rules fire.** Add a throwaway file `apps/api/internal/ledger/zz_probe.go` that imports `internal/httpapi`, and another in `internal/account/` that imports `gorm.io/gorm`-style paths is not possible without the module, so for the ORM rule use a blank import of `github.com/jmoiron/sqlx` in a throwaway file only if depguard reports before type-checking (it does, on import paths); otherwise rely on the config review. Run `golangci-lint run ./internal/ledger/...`. Expected before the rule: no depguard finding.
- [ ] **Step 2: Add the rules:** `services-no-httpapi` (files `**/internal/**` and `!**/internal/httpapi/**`, deny `.../internal/httpapi`, desc: services never know their transport), `no-orm` (files `$all`, deny `gorm.io/gorm`, `entgo.io/ent`, `github.com/jmoiron/sqlx`, `github.com/go-pg/pg`, desc: pgx and sqlc only, an ORM needs an ADR).
- [ ] **Step 3: Run** `golangci-lint run ./...` with the probe file present. Expected: depguard reports the probe. Delete the probe, run again. Expected: clean.
- [ ] **Step 4: Commit** `chore(api): depguard rules keep services transport-free and ORM-free (TKT-24)`

### Task 9: gitleaks and govulncheck in CI

**Files:**
- Create: `.github/workflows/security.yml`, `.gitleaks.toml`

- [ ] **Step 1: Write the workflow:** triggers `pull_request`, `push` to `main`, `schedule` weekly (Monday 03:00 UTC), `workflow_dispatch`; `permissions: contents: read`; job `gitleaks` (`actions/checkout@v5` with `fetch-depth: 0`, `gitleaks/gitleaks-action@v2`, `GITHUB_TOKEN`); job `govulncheck` (`actions/checkout@v5`, `actions/setup-go@v6` with `go-version-file: apps/api/go.mod`, `golang/govulncheck-action@v1` with `work-dir: apps/api`, `go-package: ./...`). Same checkout and setup-go versions as `api.yml`.
- [ ] **Step 2: Write `.gitleaks.toml`** extending the default rules with an allowlist for the documented local-only values: `.env.example`, `infra/.env.example`, `infra/test/smoke.env`, and test files (`_test.go`) that hold sentinel secrets.
- [ ] **Step 3: Verify** the YAML parses (`python3 -c 'import yaml,sys; yaml.safe_load(open(".github/workflows/security.yml"))'`) and run `go run golang.org/x/vuln/cmd/govulncheck@latest ./...` in `apps/api`. Expected: no vulnerabilities, or a list to fix or report. gitleaks is not installed locally: report that the first CI run is its first run.
- [ ] **Step 4: Commit** `ci: gitleaks and govulncheck on PRs and weekly (TKT-24)`

### Task 10: CSP for the PWA host

**Files:**
- Create: `apps/mobile/web/_headers` (copied to `build/web` by `flutter build web`)
- Modify only if the build needs it: `apps/mobile/web/index.html` (inline script moves to `apps/mobile/web/boot.js`)

- [ ] **Step 1: Write `_headers`** for `/*`: `Content-Security-Policy` with `default-src 'self'`, `script-src 'self' 'wasm-unsafe-eval' https://accounts.google.com https://www.gstatic.com`, `connect-src 'self' https://api.simpul.my.id https://api-staging.simpul.my.id https://accounts.google.com https://www.gstatic.com`, `img-src 'self' data: blob:`, `style-src 'self' 'unsafe-inline'`, `frame-src https://accounts.google.com`, `worker-src 'self' blob:`, `frame-ancestors 'none'`, `base-uri 'self'`, `form-action 'self'`; plus `X-Content-Type-Options: nosniff` and `Referrer-Policy: no-referrer`. The allowlist is a starting point: Step 3 narrows or widens it to what the build needs.
- [ ] **Step 2: Build** `flutter build web --release` in `apps/mobile` and serve `build/web` from a scratch script (in the scratchpad, not the repo) on port 5050 that adds the policy from `_headers` to every response.
- [ ] **Step 3: Verify in the browser pane:** load the app, read the console. Expected: no `Content-Security-Policy` violation and the Welcome screen renders. Adjust the policy (or move the inline script to `boot.js`) until it holds with the narrowest allowlist that works. The hosted headers are not testable before TKT-02D; say so.
- [ ] **Step 4: Commit** `feat(mobile): CSP and security headers for the PWA host (TKT-24)`

### Task 11: Spec, decision, runbook, handoff

**Files:**
- Modify: `docs/spec/02-requirements.md` (FR-SYS-03 route list), `docs/spec/08-data-schema.md` (8.4 sentence "the daily job of TKT-24 will call it"), `docs/spec/09-api-contract.md` (admin row, `ReconcileResult` shape), `docs/spec/11-security-and-privacy.md` (11.4: CORS localhost, no-store on bearer routes, `_headers`), `docs/spec/15-devops-environments-release.md` (`RATE_LIMITS` format, security pipeline now exists, `_headers`), `docs/spec/16-delivery-plan-tickets-risks.md` (TKT-24 row), `docs/spec/18-decision-log-assumptions-backlog.md` (D-87), `docs/HANDOFF.md` (own section, deferred table rows 77, 79, 181), `apps/api/internal/ledger/reconcile.go` (comment)
- Create: `docs/runbooks/reconciliation-drift.md`
- Regenerate: `docs/SIMPUL-SPEC-v1.0.md` with `make spec`

- [ ] **Step 1: Write D-87** (implementer defaults, owner review pending): which auth routes are limited and why refresh, logout and change are not; IPv6 /64 key; per-process limiter stays (single instance) and Redis or DB limiter stays deferred; `RATE_LIMITS` format; the role comes from the database seed, `ADMIN_EMAILS` is not built (11 says "ADMIN only via database seed"); drift is logged and the job returns nil; the CSP lists both API hosts until TKT-02D splits staging and production; OTP, refresh-token and audit-log cleanup jobs (8.6) are not part of this ticket.
- [ ] **Step 2: Update the other docs** listed above; the runbook covers: read the `reconciliation drift` log line, call `POST /admin/reconcile`, which invariant means what, never fix by hand-editing postings, restore from backup if needed.
- [ ] **Step 3: Run** `make spec && make check-numbers`. Expected: both succeed, `git diff --stat docs/SIMPUL-SPEC-v1.0.md` shows only the intended text.
- [ ] **Step 4: Commit** `docs: TKT-24 spec sync, D-87, runbook, handoff`

### Task 12: Sync, full check, review

- [ ] **Step 1:** `make sync-main`, then `make lint` and `cd apps/api && go test -race ./...` (Docker and disk checked first: `docker info`, `df -h /`). Expected: all green.
- [ ] **Step 2:** `3-code-audit:mp-code-review` plus `antislop-code` over `origin/main..HEAD`; fix real findings in small commits.
- [ ] **Step 3:** Do not push and do not open a PR (owner decision, TKT-23 is not done yet). Report the branch name, the numbers used (D-87, no migration) and what was not verified.
