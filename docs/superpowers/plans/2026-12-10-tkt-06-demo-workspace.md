# TKT-06 Demo Workspace Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Finish the demo workspace: rate limit `POST /auth/demo` to 10 per hour per IP and delete expired demo users with all their data every hour.

**Architecture:** `POST /auth/demo` and the 24 h `demo_expires_at` already exist (TKT-03). This ticket adds (1) a small in-memory fixed-window limiter in `internal/platform`, used by a gin middleware on the demo route, with the client IP taken from a configurable trusted proxy header; (2) `demo.Service.PurgeExpired` plus a tiny hourly runner started from `main`. Demo quotas (BR-41) wait for the domain tables, see "Deferred".

**Tech Stack:** Go (gin, pgx, sqlc, goose). No new dependency (stdlib only, so no ADR).

**Spec:** `docs/spec/02-requirements.md` FR-AUTH-09, FR-SYS-03, FR-SYS-04; `08-data-schema.md` 8.6 (retention) and the append-only guard block (`simpul.allow_purge`); `10-business-rules-and-calculations.md` BR-41, BR-42; `11-security-and-privacy.md` (demo abuse); `14-qa-strategy.md` TC-API-038; `16-delivery-plan-tickets-risks.md` TKT-06.

## Context: what already exists

- `POST /auth/demo` returns a session; demo user is role DEMO, expires in 24 h, not onboarded, no sample data (`internal/demo/service.go`).
- `auth` already rejects expired demo users on login and refresh (`service.go` around L332 and L380), so purge latency never grants access.
- Demo users cannot change password or delete the account (BR-42; `ErrDemoRestricted`).
- `store.Queries.AllowPurge` sets `simpul.allow_purge` and `DeleteUser` exist (used by account deletion in TKT-05). All current child tables cascade from `users` (`refresh_tokens`, `password_reset_otps`, `audit_log`).
- `openapi.yaml` already lists 429 for `/auth/demo`; no limiter or background job exists yet.

## Global Constraints

- Demo rate limit: **10 per hour per IP** (FR-SYS-03, spec 11). Purge: **hourly**, deletes demo users whose `demo_expires_at` has passed, with all their data (FR-SYS-04, 8.6). Demo data is gone within 25 h (NFR-PRIV-01).
- Every query filters by `user_id`; the purge is the one deliberate exception and filters by `is_demo AND demo_expires_at <= now`.
- Deletion runs inside `platform.WithTx` after `q.AllowPurge(ctx)` (journal triggers later require it).
- Never log IPs, emails, tokens. Log only counts and durations (NFR-OBS-01).
- Errors are problem+json with stable `code`; use `writeProblem(c, 429, "RATE_LIMITED", ...)` plus `Retry-After`. Check `docs/spec/09-api-contract.md` error table for the exact existing code name before writing it, and add the row if missing.
- Contract first: no new endpoint, so `openapi.yaml` only changes if the 429 response needs a `Retry-After` header; then edit it, run `make generate`, never edit generated code.
- Plain Flutter widgets (D-51); every string in both `app_id.arb` and `app_en.arb`; no `kIsWeb` in UI.
- Branch `tkt-06-demo-workspace`. Conventional Commits ending with the attribution lines from the session.

## Review Focus

1. Two demo starts from behind the tunnel: if no proxy is trusted, every visitor shares the tunnel's IP and the 11th demo of the hour is refused for everyone. Expect `TRUSTED_PROXY_CIDRS` empty to mean "use the socket address" and a test that a forged `CF-Connecting-IP` from an untrusted socket is ignored.
2. A caller who rotates `X-Forwarded-For` or `CF-Connecting-IP` must not get more than 10 demos (header only honored from a trusted proxy).
3. Limiter memory grows with unique IPs: old windows must be dropped (test with 1000 distinct keys, then advance the clock).
4. Purge must delete exactly the expired demo users and leave a registered user, an unexpired demo user, and a demo user expiring exactly at `now` boundary handled as expired (`<=`).
5. Purge when nothing is expired, and a second purge run immediately after, return 0 without error.
6. Server shutdown while the purge is mid-run: the runner stops on context cancel and `main` waits for it.

## Deferred (decided here, record in the PR)

- **Demo quotas (BR-41: 20 accounts, 15 envelopes, 25 cards, 50 assets, 25 recurring, 500 journals)** cannot be enforced yet: those tables do not exist. Each ticket that adds a limited table (08, 09, 10, 16, 20, 21) enforces its own demo limit with a test; add one line to each of those tickets in spec 16 in Task 4. This ticket only keeps the number list in one place (BR-41).
- **Idempotency, OTP and refresh-token cleanup** jobs (8.6) are separate rows; the runner added here is reusable, but only the demo purge is in scope.
- Free Funds envelope creation for new demo users waits for the envelopes migration (existing `shortcut:` in `StartDemo`).

## File Structure

- Create `apps/api/internal/platform/ratelimit.go`: `RateLimiter` (fixed window, injected clock).
- Create `apps/api/internal/platform/every.go`: `Every` hourly runner.
- Create `apps/api/internal/httpapi/ratelimit.go`: gin middleware for the demo route.
- Modify `apps/api/internal/httpapi/router.go`: `Deps.DemoLimiter`, trusted proxies setup, register middleware.
- Modify `apps/api/internal/config/config.go`: `TrustedProxyCIDRs []string`, `ClientIPHeader string`.
- Modify `apps/api/db/queries/users.sql` (+ generated `store`): `DeleteExpiredDemoUsers`.
- Modify `apps/api/internal/demo/service.go`: `PurgeExpired`.
- Modify `apps/api/cmd/api/main.go`: build limiter, start runner, wait on shutdown.
- Modify `apps/mobile/lib/features/welcome/...`: rate-limit message.
- Docs: `docs/spec/09-api-contract.md` (429 note), `15`/`.env.example` (new env names), `docs/HANDOFF.md`.

---

### Task 1: Fixed-window rate limiter

**Files:**
- Create: `apps/api/internal/platform/ratelimit.go`
- Test: `apps/api/internal/platform/ratelimit_test.go`

**Interfaces:**
- Produces: `platform.NewRateLimiter(limit int, window time.Duration, clock func() time.Time) *RateLimiter` and `func (l *RateLimiter) Allow(key string) (ok bool, retryAfter time.Duration)`.

- [ ] **Step 1: Write the failing tests** in `ratelimit_test.go` (package `platform_test`, fake clock var):
  - `TestRateLimiter_AllowsUpToLimitThenRefuses`: limit 10, window 1 h; first 10 calls for key "a" return `ok == true`; 11th returns `ok == false` and `0 < retryAfter <= time.Hour`.
  - `TestRateLimiter_KeysAreIndependent`: after "a" is exhausted, "b" still returns `ok == true`.
  - `TestRateLimiter_WindowResets`: exhaust "a", advance clock by exactly 1 h, next call returns `ok == true`.
  - `TestRateLimiter_DropsOldWindows`: call 1000 distinct keys, advance 2 h, call one more key; assert the internal count is 1 via an exported `Len() int` (test helper kept on the type).
  - `TestRateLimiter_Concurrent`: 100 goroutines call `Allow("x")` with limit 10; exactly 10 return true (run with `-race`).
- [ ] **Step 2: Run** `cd apps/api && go test ./internal/platform -run RateLimiter -race`. Expected: FAIL (undefined).
- [ ] **Step 3: Implement** with a `sync.Mutex` and `map[string]window{start time.Time; n int}`. A window starts at the first call and ends `window` later. Sweep expired entries inside `Allow` when `len(map)` exceeds 1024 and at least one window length passed since the last sweep (keeps memory bounded without a goroutine). `Len()` returns the current map size.
- [ ] **Step 4: Run** the same command. Expected: PASS.
- [ ] **Step 5: Commit** `feat(api): fixed-window rate limiter`.

---

### Task 2: Demo route limit with trusted client IP

**Files:**
- Modify: `apps/api/internal/config/config.go` (+ `config_test.go`), `apps/api/internal/httpapi/router.go`, `apps/api/cmd/api/main.go`, `.env.example`, `infra/.env.example`
- Create: `apps/api/internal/httpapi/ratelimit.go`
- Test: `apps/api/internal/httpapi/demo_ratelimit_test.go`

**Interfaces:**
- Consumes: `platform.RateLimiter` from Task 1.
- Produces: `Deps.DemoLimiter *platform.RateLimiter` (nil means no limit, so existing tests keep passing); `config.Config.TrustedProxyCIDRs []string` from env `TRUSTED_PROXY_CIDRS` (comma separated, empty by default) and `config.Config.ClientIPHeader string` from env `CLIENT_IP_HEADER` (default empty; staging/prod compose sets `CF-Connecting-IP`).

- [ ] **Step 1: Write the failing tests.**
  - Config (`config_test.go`): `TRUSTED_PROXY_CIDRS="172.16.0.0/12, 10.0.0.0/8"` yields two trimmed entries; an invalid CIDR returns an error naming the key; unset gives nil.
  - HTTP (`demo_ratelimit_test.go`, `httpapi_test` package, router built like `routerWithDemo` with a stub `DemoStarter` and `Deps.DemoLimiter = platform.NewRateLimiter(10, time.Hour, clock)`):
    - `TestDemoRateLimit_11thRequestIs429`: 10 requests from `RemoteAddr` `203.0.113.5:1111` return 201; the 11th returns 429, body `code` equals the problem code from Global Constraints, header `Retry-After` is a positive integer of seconds.
    - `TestDemoRateLimit_OtherIPUnaffected`: after the first IP is limited, `203.0.113.6` still gets 201.
    - `TestDemoRateLimit_IgnoresForgedHeaderFromUntrustedPeer`: no trusted proxies configured; 11 requests that each carry a different `CF-Connecting-IP` but the same `RemoteAddr` still end in 429.
    - `TestDemoRateLimit_UsesHeaderFromTrustedProxy`: `Deps.TrustedProxies = []string{"10.0.0.0/8"}`, `Deps.ClientIPHeader = "CF-Connecting-IP"`, `RemoteAddr` `10.1.2.3:9`; requests with header `198.51.100.1` are counted per header value (11th for that value is 429, a different header value is 201).
    - `TestRateLimit_OnlyDemoRoute`: 15 `POST /auth/login` requests (stub auth) are never 429.
- [ ] **Step 2: Run** `go test ./internal/config ./internal/httpapi -run 'Demo|Trusted|RateLimit'`. Expected: FAIL.
- [ ] **Step 3: Implement.**
  - `config.Load` parses the two env vars; validate each CIDR with `net.ParseCIDR`.
  - `Deps` gains `DemoLimiter`, `TrustedProxies []string`, `ClientIPHeader string`. In `NewRouter`: `r.SetTrustedProxies(deps.TrustedProxies)` (empty slice means trust none); when `ClientIPHeader != ""` set `r.RemoteIPHeaders = []string{deps.ClientIPHeader}`. Gin then returns the header value only when the socket peer is trusted.
  - `demoRateLimit(l *platform.RateLimiter) MiddlewareFunc` in `httpapi/ratelimit.go`, same shape as `webCookieGuard`: act only on `POST` with `c.FullPath() == basePath+"/auth/demo"`; key is `c.ClientIP()`; on refusal set `Retry-After` (whole seconds, rounded up), `writeProblem(c, 429, ...)`, `c.Abort()`. Add it to the `Middlewares` list before `requireUser`.
  - `main.go`: `platform.NewRateLimiter(10, time.Hour, time.Now)` passed as `DemoLimiter`; pass config values through.
  - Add both env names, commented and empty, to `.env.example` and `infra/.env.example`, with one line saying prod behind cloudflared sets `CLIENT_IP_HEADER=CF-Connecting-IP` and the compose network CIDR.
- [ ] **Step 4: Run** the same command plus `go test ./...`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(api): rate limit demo start per client IP`.

---

### Task 3: Purge expired demo users, hourly

**Files:**
- Modify: `apps/api/db/queries/users.sql` (then `make generate` for sqlc), `apps/api/internal/demo/service.go`, `apps/api/cmd/api/main.go`
- Create: `apps/api/internal/platform/every.go`
- Test: `apps/api/internal/demo/purge_test.go`, `apps/api/internal/platform/every_test.go`

**Interfaces:**
- Produces: `(*demo.Service).PurgeExpired(ctx context.Context) (int, error)`; `platform.Every(ctx context.Context, interval time.Duration, log *slog.Logger, name string, fn func(context.Context) error)` which runs `fn` once immediately, then every `interval`, until `ctx` is cancelled, and **returns only after** an in-flight `fn` finishes.
- Query: `-- name: DeleteExpiredDemoUsers :execrows` with `DELETE FROM users WHERE is_demo AND demo_expires_at <= $1`.

- [ ] **Step 1: Write the failing tests.**
  - `purge_test.go` (package `demo_test`, uses `testdb.New(t)` and the existing `newService` helper):
    - `TestPurgeExpired_DeletesOnlyExpiredDemos`: seed with a clock: demo A started at T (expires T+24h), demo B started at T+12h, one registered user (via `auth` register helper used in existing tests). Purge at `T+24h` returns 1; A and its `refresh_tokens` rows are gone; B and the registered user remain. Purge again at the same time returns 0. Purge at `T+36h` returns 1 (B gone), registered user still present.
    - `TestPurgeExpired_RemovesAllChildRows`: demo has a refresh token, a password reset OTP row inserted directly, and an audit row; after purge `SELECT count(*)` on all three tables filtered by that user id is 0 (this is the TC-API-038 shape; the "with journals" half is added by TKT-10 when `journal_entries` exists, leave a `// TODO(TKT-10)` free note in the plan, not in code).
  - `every_test.go`: `TestEvery_RunsImmediatelyThenOnTick` with a 10 ms interval counts at least 3 calls in 100 ms and stops after cancel; `TestEvery_WaitsForInFlightRun` has `fn` block on a channel, cancels the context, asserts `Every` has not returned until `fn` is released; `TestEvery_ErrorIsLoggedNotFatal` `fn` returns an error twice and the loop keeps running (check the logger buffer contains the job name, no other detail).
- [ ] **Step 2: Run** `go test ./internal/demo ./internal/platform -run 'Purge|Every'`. Expected: FAIL.
- [ ] **Step 3: Implement.**
  - Add the sqlc query, run `make generate` from the repo root, commit only the generated diff it produces.
  - `PurgeExpired`: one `platform.WithTx` that calls `q.AllowPurge(ctx)` then `q.DeleteExpiredDemoUsers(ctx, s.clock())` and returns the row count.
  - `Every`: `time.Ticker`, run `fn` inline (no overlapping runs), log `slog` info `"job done"` with `name` and `durationMs`, error log with `name` only.
  - `main.go`: after building `demoSvc`, start `platform.Every(ctx, time.Hour, log, "demo-purge", func(ctx) error { n, err := demoSvc.PurgeExpired(ctx); log.Info("demo purge", "deleted", n); return err })` in a goroutine tracked by a `sync.WaitGroup`; after `srv.Shutdown`, `wg.Wait()` before the deferred `pool.Close()`.
- [ ] **Step 4: Run** the same command plus `go test ./... -race` and `cd apps/api && make lint`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(api): hourly purge of expired demo users`.

---

### Task 4: Mobile message, docs, handoff

**Files:**
- Modify: `apps/mobile/lib/features/welcome/presentation/welcome_controller.dart`, `welcome_screen.dart`, `apps/mobile/lib/l10n/app_id.arb`, `app_en.arb` (then `flutter gen-l10n` as the project already does)
- Test: `apps/mobile/test/features/welcome/` (extend the existing welcome test)
- Modify docs: `docs/spec/09-api-contract.md`, `docs/spec/16-delivery-plan-tickets-risks.md`, `docs/HANDOFF.md`, `CLAUDE.md` status line

- [ ] **Step 1: Write the failing widget test**: when the repository throws a dio error with status 429, the welcome screen shows the new key `demoRateLimited` (en: "Too many demo starts from this network. Try again in a while."; id: "Terlalu banyak percobaan demo dari jaringan ini. Coba lagi nanti."), not `errorGeneric`. Find how the screen maps errors today by reading `welcome_screen.dart` first; reuse that path, add one branch for 429.
- [ ] **Step 2: Run** `cd apps/mobile && flutter test test/features/welcome`. Expected: FAIL.
- [ ] **Step 3: Implement** the branch and add both ARB keys; run `flutter analyze` and the full `flutter test`.
- [ ] **Step 4: Docs.**
  - `09-api-contract.md`: under `POST /auth/demo` note "429 after 10 starts per hour per client IP; `Retry-After` in seconds".
  - `16-...md`: append to the rows of TKT-08, 09, 10, 16, 20, 21 the words "demo limit (BR-41)" in the deliverable column.
  - `HANDOFF.md`: TKT-06 status, new env names `TRUSTED_PROXY_CIDRS`, `CLIENT_IP_HEADER`, and the note that the limiter is in memory (one API process; revisit if a second instance is ever run, `shortcut:` comment on `RateLimiter`).
- [ ] **Step 5: Commit** `feat(mobile): demo rate limit message` and `docs: TKT-06 contract, env and handoff`.

---

### Task 5: Verify and finish

- [ ] **Step 1:** From the repo root run `make lint test`. Expected: all green.
- [ ] **Step 2:** Manual check with `make dev-db` and `cd apps/api && make run`: send 11 `curl -s -o /dev/null -w "%{http_code}\n" -X POST -H "X-Client: android" localhost:8080/api/v1/auth/demo`; expect ten 201 and one 429.
- [ ] **Step 3:** In `psql`, set one demo user's `demo_expires_at` to the past, restart the API, confirm the row is gone and the log line `demo purge deleted=1` appears.
- [ ] **Step 4:** Push the branch `tkt-06-demo-workspace` and tell the owner what to review line by line: the purge transaction (Task 3) and the trusted-proxy rule (Task 2). Do not open a PR unless asked.

## Self-review

- **Spec coverage:** FR-AUTH-09 (exists; rate limit Task 2), FR-SYS-03 demo limit (Task 2), FR-SYS-04 and 8.6 hourly purge (Task 3), TC-API-038 (Task 3, journals half deferred to TKT-10), BR-41 demo quotas (deferred with named owners in Task 4), BR-42 (exists).
- **Types:** `RateLimiter.Allow(string) (bool, time.Duration)` is used the same way in Tasks 1 and 2; `PurgeExpired` and `Every` signatures match between Task 3 tests and `main.go`.
- **Proportion:** four implementation tasks for a ticket sized S; no new dependency, no new migration.
