# TKT-03 Email Auth Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use subagent-driven-development (recommended) or executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

## Context

PR #2 (TKT-02 walking skeleton) is merged into `origin/main` (2eb16d8). Next on the critical path is TKT-03 (email auth), which unblocks 04, 05, 06, 08 and 21; the owner asked to plan TKT-04 (Google Sign-In) together with it. Today the API only has `POST /auth/demo`, which creates a demo user but returns no tokens, and the Flutter app has one welcome screen with no session. After these two tickets a person can register/log in with email or Google, stay signed in across reloads (web cookie) and app restarts (Android secure storage), and log out.

Owner decisions (2026-12-04):
- TKT-03 also makes `POST /auth/demo` return a full session. Login rate limiting stays in TKT-24; `audit_log` waits for TKT-05.
- Common-password list: download SecLists NCSC top-100k once, keep entries ≥ 10 characters, embed in the repo.
- TKT-04: owner creates a Google Cloud web client ID (origin `http://localhost:5050`); Google login verified on web locally; Android only built in CI and tried on a phone in TKT-02D.
- Two plans, two branches, two PRs, sequential. On execution, Task 0 of each ticket copies its half of this file to `docs/superpowers/plans/2026-12-04-tkt-03-email-auth.md` / `2026-12-04-tkt-04-google-sign-in.md`.

**Spec:** `docs/spec/02-requirements.md` (FR-AUTH-01..05, 08, 09, 10; NFR-SEC-01, NFR-OBS-01), `09-api-contract.md` (9.1, 9.2, 9.4), `08-data-schema.md` 8.3 (`refresh_tokens`), `10-…` BR-42/43, `11-security-and-privacy.md`, `14-qa-strategy.md` TC-API-001..005, `05-user-flows…` SCR-M02/M03, ADR-0011.

**Tech stack:** Go (Gin strict server from oapi-codegen, pgx + sqlc, goose), `golang-jwt/jwt/v5`, `golang.org/x/crypto/argon2`, `coreos/go-oidc/v3` (TKT-04); Flutter (Riverpod 3, go_router, dio, generated `simpul_api`), `flutter_secure_storage`, `google_sign_in` 7 + `google_sign_in_web` (TKT-04).

## Global Constraints

- Contract first: edit `packages/contract/openapi.yaml`, run `make generate` (Go + Dart), never edit generated code. `make generate` twice gives no diff.
- Every new dependency gets an ADR before the code (ADR-0013 in TKT-03, ADR-0014 in TKT-04).
- Access token: HS256 JWT, 15 minutes. Refresh token: 256-bit random, stored as SHA-256 hex (`char(64)`), 30 days, rotated on every use; reuse of a rotated token revokes the whole family (ADR-0011, FR-AUTH-04).
- Argon2id m = 64 MiB (65536 KiB), t = 3, p = 2 (BR-43, A-15). Password ≥ 10 characters (runes), not in the common list. Email trimmed and lower-cased.
- Web: refresh token only in cookie `simpul_refresh`, `HttpOnly; SameSite=Strict; Path=/api/v1/auth`, `Secure` unless `APP_ENV=local`; access token in memory only. Android: both tokens in the body, refresh token in `flutter_secure_storage`.
- Cookie endpoints (`/auth/refresh`, `/auth/logout`) with `X-Client: web` require `X-Requested-With: simpul` and `Origin` == `APP_ORIGIN`, else 403 FORBIDDEN.
- Login failures are generic: unknown email and wrong password give identical 401 INVALID_CREDENTIALS bodies (except `requestId`).
- Never log passwords, tokens, emails (NFR-OBS-01). Errors are problem+json with stable `code`; 500 never leaks causes.
- `Cache-Control: no-store` on every `/api/v1/auth/*` response.
- Flutter: plain Material widgets only (D-51); every interactive widget has `Semantics(identifier: SemanticsIds.x)` as `screen.element.kind`; every string in both `app_id.arb` and `app_en.arb`; no `kIsWeb` outside `PlatformCapabilities` (conditional imports allowed in `lib/core`).
- Branch `tkt-03-email-auth` / `tkt-04-google-sign-in` from fresh `main`; Conventional Commits ending with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Skills while executing: `2-coding:test-driven-development`, `2-coding:ponytail`, `golang-testing`, `golang-database`, `golang-concurrency` (refresh locking), `flutter-apply-architecture-best-practices`, `flutter-setup-declarative-routing`; end with `3-code-audit:mp-code-review` + `antislop-code`.

---

# Part 1 — TKT-03 Email auth

**Goal:** register, login, refresh rotation, logout, me, and a demo that returns a session, end to end on API, Android build and PWA.

**Architecture:** `internal/auth` owns passwords, JWTs, refresh rotation and the user profile mapping; `internal/demo` creates the demo user and asks auth to issue the session inside the same tx. `internal/httpapi` maps DTOs, sets/reads the cookie, enforces bearer auth through the generated `BearerAuthScopes` marker, and maps service errors to problems centrally. Flutter gets an `auth` feature (data: repository, token store, interceptor; presentation: session controller, login/register/home screens) and a router that redirects on session state.

## Review Focus (TKT-03)

1. **Two refreshes with the same token at once** (two tabs, parallel requests after a 15-minute idle): server serializes with `SELECT … FOR UPDATE`, exactly one wins, the other gets REFRESH_REUSED (spec behaviour); the client must single-flight its refresh so this never happens from one app instance. Tests: Task 2 (server concurrency), Task 5 (client single-flight).
2. **Email written differently** (`" User@Mail.COM "`) at register and at login maps to one account; duplicate register returns 409 EMAIL_TAKEN. Test: Task 2.
3. **User enumeration**: unknown email vs wrong password vs Google-only user (no password hash) all return the same 401 body and run one Argon2 verify (dummy hash). Tests: Task 2, Task 3.
4. **Web reload keeps the session**: cookie must reach the API from `http://localhost:5050` → `http://localhost:18080` (same site; not `127.0.0.1`), and not carry `Secure` on local http. Tests: Task 3 (cookie attributes), Task 4 (CookieSecure by env), Task 7 manual reload check.
5. **Access token expiring mid-session**: one 401 UNAUTHENTICATED on a protected call triggers one refresh and one retry, never a loop; `/auth/*` 401s are not intercepted. Test: Task 5.

### Task 0: Branch

- [ ] `git checkout main && git pull --ff-only && git checkout -b tkt-03-email-auth`
- [ ] Copy Part 1 of this plan to `docs/superpowers/plans/2026-12-04-tkt-03-email-auth.md`; commit `docs: add TKT-03 plan`.

### Task 1: ADR-0013 and auth primitives (passwords, tokens, errors)

**Files:**
- Create: `docs/adr/0013-auth-libraries.md` (golang-jwt/jwt v5, x/crypto argon2, flutter_secure_storage; alternatives: hand-rolled JWT, bcrypt, shared_preferences) + row in `docs/adr/README.md`
- Create: `apps/api/internal/auth/password.go`, `apps/api/internal/auth/common_passwords.txt`, `apps/api/internal/auth/token.go`, `apps/api/internal/auth/errors.go`
- Test: `apps/api/internal/auth/password_test.go`, `apps/api/internal/auth/token_test.go`
- Modify: `apps/api/go.mod` (promote `github.com/golang-jwt/jwt/v5`, `golang.org/x/crypto` to direct)

**Interfaces — Produces:**
```go
// errors.go
var ErrUnauthenticated, ErrInvalidCredentials, ErrRefreshReused, ErrEmailTaken error
type FieldError struct{ Field, Code string }
type ValidationError struct{ Fields []FieldError } // implements error
// password.go
func HashPassword(pw string) (string, error)          // PHC: $argon2id$v=19$m=65536,t=3,p=2$<salt b64>$<key b64>, salt 16 B, key 32 B
func VerifyPassword(encoded, pw string) (bool, error) // params read from the string; constant-time compare
func PasswordProblem(pw string) string                // "" | "TOO_SHORT" (<10 runes) | "TOO_LONG" (>128 runes) | "TOO_COMMON"
// token.go
const AccessTTL = 15 * time.Minute; const RefreshTTL = 30 * 24 * time.Hour
type Tokens struct{ /* secret, now */ }
func NewTokens(secret []byte, now func() time.Time) *Tokens
func (t *Tokens) IssueAccess(userID uuid.UUID) (token string, expiresAt time.Time, err error) // claims sub, iat, exp, iss "simpul"
func (t *Tokens) ParseAccess(token string) (uuid.UUID, error)                                // any failure → ErrUnauthenticated
func NewRefreshToken() (raw, hash string, err error) // raw = base64url(32 random bytes), 43 chars
func HashRefreshToken(raw string) string             // hex(sha256(raw))
```

- [ ] **Step 1: Build the common list.** Download (owner approved) `https://raw.githubusercontent.com/danielmiessler/SecLists/master/Passwords/Common-Credentials/100k-most-used-passwords-NCSC.txt` into the scratchpad, keep lines with ≥ 10 runes, lower-case, sort -u, write `common_passwords.txt` with a first comment line naming the source URL, commit sha and MIT license. Embed with `//go:embed`; lookup is lower-cased.
- [ ] **Step 2: Failing tests.**
  - `TestHashPassword_SpecParams`: prefix `$argon2id$v=19$m=65536,t=3,p=2$`; two hashes of the same password differ.
  - `TestVerifyPassword`: right → true; wrong → false; malformed string → error.
  - `TestPasswordProblem` table: `"ééééééééé"` (9 runes) → TOO_SHORT; `"éééééééééé"` (10 runes, not common) → `""`; `"1234567890"` → TOO_COMMON; `"Password123"` → TOO_COMMON if `password123` is in the file (assert on a line read from the file); 129 runes → TOO_LONG.
  - `TestAccessToken_RoundTrip`; `TestAccessToken_Expired` (clock + 15m + 1s → ErrUnauthenticated); `TestAccessToken_RejectsOtherSecret`, `_RejectsHS512`, `_RejectsAlgNone`, `_RejectsWrongIssuer`.
  - `TestNewRefreshToken`: 43 chars, url-safe alphabet, hash = 64 hex chars = `HashRefreshToken(raw)`, two calls differ.
- [ ] **Step 3: Run** `cd apps/api && go test ./internal/auth/...` → FAIL (undefined).
- [ ] **Step 4: Implement.** `jwt.NewParser(jwt.WithValidMethods([]string{"HS256"}), jwt.WithIssuer("simpul"), jwt.WithExpirationRequired(), jwt.WithTimeFunc(now))`.
- [ ] **Step 5: Run** → PASS; `make lint` clean.
- [ ] **Step 6: Commit** `feat(auth): argon2id passwords, access tokens and refresh token helpers (ADR-0013)`.

### Task 2: refresh_tokens migration and auth service

**Files:**
- Create: `apps/api/db/migrations/00002_refresh_tokens.sql` (spec 8.3 `refresh_tokens` DDL verbatim + its two indexes; Down drops table)
- Create: `apps/api/db/queries/auth.sql`; regenerate `internal/store`
- Create: `apps/api/internal/auth/profile.go` (move `Profile` + `fromUser` out of `internal/demo/service.go`, exported as `ProfileFromUser`)
- Create: `apps/api/internal/auth/service.go`
- Modify: `apps/api/internal/demo/service.go` (StartDemo issues a session in the same `platform.WithTx`)
- Test: `apps/api/internal/auth/service_test.go`, `apps/api/internal/demo/service_test.go`

**Queries (sqlc names):** `CreateUser(email, password_hash, display_name) :one`, `GetUserByEmail :one`, `CreateRefreshToken(user_id, family_id, token_hash, client, expires_at, user_agent) :exec`, `GetRefreshTokenForUpdate(token_hash) :one` (`FOR UPDATE`), `MarkRefreshRotated(id, rotated_at) :exec`, `RevokeRefreshFamily(family_id, revoked_at) :exec` (`WHERE revoked_at IS NULL`). Times come from the service clock, not `now()`, so tests control them.

**Interfaces — Consumes:** Task 1. `platform.WithTx(ctx, pool, func(q *store.Queries) error)`.
**Produces:**
```go
type Client string // ClientAndroid = "android", ClientWeb = "web"
type Session struct { AccessToken string; AccessExpiresAt time.Time; RefreshToken string; RefreshExpiresAt time.Time; User Profile }
type RegisterInput struct { Email, Password, DisplayName string; Client Client; UserAgent string }
type LoginInput struct { Email, Password string; Client Client; UserAgent string }
func NewService(pool *pgxpool.Pool, tokens *Tokens, now func() time.Time) *Service
func (s *Service) Register(ctx, RegisterInput) (Session, error) // ValidationError | ErrEmailTaken
func (s *Service) Login(ctx, LoginInput) (Session, error)       // ErrInvalidCredentials
func (s *Service) Refresh(ctx, raw string, c Client, ua string) (Session, error) // ErrUnauthenticated | ErrRefreshReused
func (s *Service) Logout(ctx, raw string) error                  // unknown token → nil
func (s *Service) Me(ctx, userID uuid.UUID) (Profile, error)     // missing user → ErrUnauthenticated
func (s *Service) IssueSession(ctx, q *store.Queries, u store.User, c Client, ua string) (Session, error) // new family
// demo
func NewService(pool *pgxpool.Pool, sessions *auth.Service, clock func() time.Time) *demo.Service
func (s *Service) StartDemo(ctx, c auth.Client, ua string) (auth.Session, error)
```
Rules the tests pin: validation collects all field errors (`email`: INVALID via `net/mail` + max 254; `displayName`: REQUIRED / TOO_LONG > 60 runes after trim; `password`: `PasswordProblem`); hash before opening the tx; unique violation on email → ErrEmailTaken; user agent truncated to 200. Login with unknown email or NULL `password_hash` verifies against a package-level dummy hash (computed once) and returns ErrInvalidCredentials. Refresh order inside the tx: not found → ErrUnauthenticated; `rotated_at` set → revoke family, **commit**, ErrRefreshReused; revoked, expired, client mismatch, or demo user past `demo_expires_at` → ErrUnauthenticated; else mark rotated, insert successor in the same family with a fresh 30 days. Keep the `// shortcut:` comment for Free Funds (FR-ENV-01, TKT-09) on Register too.

- [ ] **Step 1: Failing tests** (testdb, injected clock):
  - `TestRegister_CreatesUserAndSession` (TC-API-001): email `" User@Mail.COM "` stored as `user@mail.com`, `HasPassword` true, access token parses to the user id, refresh row exists with client.
  - `TestRegister_DuplicateEmail` (TC-API-001): second register with `"user@mail.com"` → `ErrEmailTaken`.
  - `TestRegister_ValidationCollectsFields`: bad email + empty name + short password → `ValidationError` with exactly those 3 field/code pairs.
  - `TestLogin_GenericFailure` (TC-API-002): wrong password, unknown email, and a user inserted with `google_sub` and NULL hash → all `ErrInvalidCredentials`; `" USER@mail.com "` with right password → success.
  - `TestRefresh_RotatesThenReuseRevokesFamily` (TC-API-005): refresh A → B; refresh A again → `ErrRefreshReused`; refresh B → `ErrUnauthenticated`.
  - `TestRefresh_Expired` (clock + 30d + 1s), `TestRefresh_ClientMismatch`, `TestRefresh_ExpiredDemoUser` → `ErrUnauthenticated`.
  - `TestRefresh_ConcurrentSameToken`: 2 goroutines, same token → exactly one success, one `ErrRefreshReused`.
  - `TestLogout_RevokesFamily` (then refresh → ErrUnauthenticated); `TestLogout_UnknownToken` → nil.
  - `TestMe_DeletedUser` → `ErrUnauthenticated`.
  - demo: `TestStartDemo_ReturnsSession` — user is demo, access token parses to its id, refresh row exists.
- [ ] **Step 2: Run** `go test ./internal/auth/... ./internal/demo/...` → FAIL.
- [ ] **Step 3: Implement** migration, queries, `make generate`, service, demo change. Detect unique violation with `pgconn.PgError` code `23505` and constraint `users_email_key`.
- [ ] **Step 4: Run** → PASS with `-race`.
- [ ] **Step 5: Commit** `feat(auth): refresh token rotation with family revocation, register and login`.

### Task 3: Contract, handlers, bearer middleware, cookie

**Files:**
- Modify: `packages/contract/openapi.yaml`; regenerate `apps/api/internal/httpapi/api.gen.go` and `packages/api_client_dart`
- Create: `apps/api/internal/httpapi/auth.go` (handlers, cookie helpers), `apps/api/internal/httpapi/authmw.go` (bearer, web cookie guard, no-store), `apps/api/internal/httpapi/errors.go` (service error → problem)
- Modify: `apps/api/internal/httpapi/server.go` (demo handler, `toMe` takes `auth.Profile`), `router.go` (Deps, middlewares, `HandlerErrorFunc` uses the mapping)
- Test: `apps/api/internal/httpapi/auth_test.go`; update `demo_test.go`, `httpapi_test.go`

**Contract changes:**
- `securitySchemes.bearerAuth` (http, bearer, JWT). Global default stays public (`security: []` per op).
- New parameter `XClientRequired` (same enum, `required: true`) on register, login, refresh, logout, demo.
- Schemas: `RegisterRequest {email, password, displayName}`, `LoginRequest {email, password}`, `RefreshRequest {refreshToken?}` (body optional; web sends none), `Session {accessToken, accessTokenExpiresAt (date-time), refreshToken? (absent for web), user: Me}`. `DemoSession` is replaced by `Session`.
- Ops: `POST /auth/register` 201 Session / 400 / 409; `POST /auth/login` 200 / 400 / 401; `POST /auth/refresh` 200 / 401 / 403; `POST /auth/logout` 204 / 403; `GET /auth/me` (`security: [bearerAuth: []]`) 200 Me / 401; `POST /auth/demo` 201 Session. Session responses document a `Set-Cookie` response header; refresh/logout descriptions document the `simpul_refresh` cookie, `X-Requested-With: simpul` and the Origin check (no cookie parameter in the contract: browsers set it, the Dart client must not).

**Interfaces — Consumes:** Task 2 `Service` methods, `auth.Tokens.ParseAccess`.
**Produces (`httpapi.Deps`):** `Auth AuthService` (interface with Register, Login, Refresh, Logout, Me), `Tokens interface{ ParseAccess(string) (uuid.UUID, error) }`, `Demo DemoStarter` (`StartDemo(ctx, auth.Client, string) (auth.Session, error)`), `CookieSecure bool`. Helper `userIDFrom(ctx) uuid.UUID`.

Design notes for the implementer:
- Bearer: pass `requireUser` in `GinServerOptions.Middlewares`; it acts only when the generated wrapper has set `BearerAuthScopes` on the gin context (verify in `api.gen.go` that the wrapper sets it before running middlewares; if not, key off the operation path). Missing/invalid → 401 UNAUTHENTICATED, abort.
- Cookie: read with `ctx.(*gin.Context).Cookie("simpul_refresh")` (strict handlers receive the gin context); write `Set-Cookie` via the generated response `Headers` using `http.Cookie{…}.String()`; logout clears with `MaxAge: -1`.
- Web cookie guard: router middleware for POST `/api/v1/auth/refresh` and `/api/v1/auth/logout` when `X-Client: web`.
- Error mapping table: ValidationError → 400 VALIDATION_FAILED with `errors`; ErrInvalidCredentials → 401 INVALID_CREDENTIALS; ErrUnauthenticated → 401 UNAUTHENTICATED; ErrRefreshReused → 401 REFRESH_REUSED; ErrEmailTaken → 409 EMAIL_TAKEN; anything else → existing 500 path.

- [ ] **Step 1: Contract** edit, `npx @redocly/cli lint` (via `make contract-lint`), `make generate`. The build now fails on the strict interface — expected.
- [ ] **Step 2: Failing tests** (`auth_test.go`, real service on testdb):
  - `TestRegister_Android201`: body has `accessToken`, `refreshToken`, `user.email == "user@mail.com"`, `hasPassword == true`; no `Set-Cookie`; `Cache-Control: no-store`.
  - `TestRegister_WebSetsCookie`: no `refreshToken` key; `Set-Cookie` has `simpul_refresh=`, `HttpOnly`, `SameSite=Strict`, `Path=/api/v1/auth`, and `Secure` only when `CookieSecure` (run both).
  - `TestRegister_MissingXClient` → 400 VALIDATION_FAILED. `TestRegister_WeakPassword` → 400, `errors == [{field: password, code: TOO_SHORT}]`. `TestRegister_Duplicate` → 409 EMAIL_TAKEN.
  - `TestLogin_IdenticalFailures` (TC-API-002): bodies equal after deleting `requestId`.
  - `TestRefresh_WebCookieFlow`: cookie + `X-Requested-With: simpul` + `Origin: http://localhost:5050` → 200 with a new cookie value; missing header → 403 FORBIDDEN; `Origin: http://evil.test` → 403.
  - `TestRefresh_ReuseHTTP` (TC-API-005) → 401 REFRESH_REUSED.
  - `TestLogout_ClearsCookie`: 204, `Set-Cookie` contains `Max-Age=0`; refresh afterwards → 401 UNAUTHENTICATED.
  - `TestMe`: valid bearer → 200 Me; no header, `Bearer x`, expired token → 401 UNAUTHENTICATED.
  - `TestPostAuthDemo_Created` (updated): 201 with `accessToken`; `GET /auth/me` with it → `isDemo == true`, `demoExpiresAt` ≈ +24h.
- [ ] **Step 3: Run** `go test ./internal/httpapi/...` → FAIL.
- [ ] **Step 4: Implement** handlers, middlewares, mapping.
- [ ] **Step 5: Run** `make lint test` in `apps/api` → PASS; `make generate` twice → no diff.
- [ ] **Step 6: Commit** `feat(api): email auth endpoints, bearer middleware and web refresh cookie`.

### Task 4: Config, wiring and stack secrets

**Files:** `apps/api/internal/config/config.go` (+ test), `apps/api/cmd/api/main.go`, `.env.example`, `infra/docker-compose.yml`, `infra/.env.example`, `infra/test/smoke.env`, `infra/test/compose_smoke.sh` (unset list), `Makefile` (stack-up hint), `CLAUDE.md` (stack line), CI `image` job if it builds its own env.

**Produces:** `Config.JWTSecret []byte` (env `JWT_SECRET`, required everywhere, ≥ 32 bytes), `Config.CookieSecure bool` (= `AppEnv != "local"`).

- [ ] **Step 1: Failing tests** in `config_test.go`: missing `JWT_SECRET` → error; 31 bytes → error; 32 bytes → ok; `CookieSecure` false for local, true for staging/prod.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement**; wire `auth.NewTokens`, `auth.NewService`, `demo.NewService(pool, authSvc, time.Now)` in `main.go`. `.env.example`: a ≥ 32-char value marked local-only; compose: `JWT_SECRET: ${JWT_SECRET:?set JWT_SECRET in .env}`; `infra/.env.example`: empty + hint `openssl rand -base64 48`; `smoke.env`: smoke-only value.
- [ ] **Step 4: Run** `make lint test` (root) and `make infra-test` → PASS.
- [ ] **Step 5: Commit** `feat(config): JWT_SECRET and cookie Secure flag per environment`.

### Task 5: Flutter session data layer

**Files:**
- Modify: `apps/mobile/pubspec.yaml` (`flutter_secure_storage`), `lib/core/api_client.dart`
- Create: `lib/core/http_credentials.dart` (conditional export of `_io.dart` / `_web.dart`): `void configureCredentials(Dio dio)`; web sets `BrowserHttpClientAdapter(withCredentials: true)` and header `X-Requested-With: simpul`, io does nothing
- Create: `lib/core/api_error.dart`: `String? problemCode(Object error)` (reads `code` from a `DioException` response, null otherwise)
- Create: `lib/features/auth/data/token_store.dart`, `auth_repository.dart`, `auth_interceptor.dart`
- Create: `lib/features/auth/presentation/session_controller.dart`
- Modify: `lib/features/welcome/data/demo_repository.dart` (demo now returns a session → goes through `AuthRepository.startDemo`; delete `DemoRepository` if nothing else uses it)
- Test: `test/auth_interceptor_test.dart`, `test/session_controller_test.dart`, `test/auth_repository_test.dart`

**Produces:**
```dart
abstract interface class TokenStore { Future<String?> read(); Future<void> write(String token); Future<void> clear(); }
class SecureTokenStore implements TokenStore {}   // key 'refresh_token'
class CookieTokenStore implements TokenStore {}   // web: read → null, write/clear no-op
final tokenStoreProvider;                          // picks by platformCapabilitiesProvider.isWeb
class AccessToken { String? value; }               // in-memory, provider accessTokenProvider
class AuthSession { final String accessToken; final Me user; }
abstract interface class AuthRepository {
  Future<AuthSession> register({required String email, required String password, required String displayName});
  Future<AuthSession> login({required String email, required String password});
  Future<AuthSession> startDemo();
  Future<AuthSession?> restore();   // refresh using stored token (android) or cookie (web); null on 401 or no token
  Future<void> logout();            // clears store and access token even if the call fails
}
class AuthInterceptor extends Interceptor { AuthInterceptor(AccessToken token, Future<bool> Function() refresh, Dio dio); }
class SessionController extends AsyncNotifier<Me?> { Future<void> signedIn(AuthSession s); Future<void> logout(); Future<bool> refreshAccess(); }
final sessionControllerProvider;
```
`refreshAccess` is single-flight (keeps the in-flight `Future`); the interceptor adds `Authorization: Bearer`, and on a 401 with code `UNAUTHENTICATED` for a path not under `/auth/` calls `refresh` once, retries once with the new token, otherwise passes the error on; a failed refresh sets the session to `null`. The interceptor reads the controller lazily through `ref.read` inside the closure to avoid a provider cycle.

- [ ] **Step 1: Failing tests** (fake `HttpClientAdapter` in test, no new dev dependency):
  - `two parallel 401s trigger one refresh and both retry with the new token`.
  - `refresh failure leaves the error and signs out`.
  - `401 from /auth/login is not intercepted`.
  - `restore returns null when the store is empty on android` / `stores the new refresh token after restore`.
  - `logout clears the store even when the API call fails`.
- [ ] **Step 2: Run** `cd apps/mobile && flutter test` → FAIL. **Step 3: Implement.** **Step 4:** `flutter analyze && flutter test` → PASS.
- [ ] **Step 5: Commit** `feat(mobile): session storage, refresh interceptor and session controller`.

### Task 6: Flutter screens and routing (SCR-M02, SCR-M03, placeholder home)

**Files:**
- Modify: `lib/app/router.dart`, `lib/app/app.dart` (router built from a `ProviderScope`-aware widget, `refreshListenable` bridged from `sessionControllerProvider`), `lib/features/welcome/presentation/welcome_screen.dart` (+ "Masuk"/"Daftar" buttons; demo → signed in), `lib/core/semantics_ids.dart`, `lib/l10n/app_id.arb`, `lib/l10n/app_en.arb`
- Create: `lib/app/auth_redirect.dart`, `lib/features/auth/presentation/login_screen.dart`, `register_screen.dart`, `login_controller.dart`, `register_controller.dart`, `lib/features/home/presentation/home_screen.dart` (greeting + logout; onboarding comes in TKT-07)
- Test: `test/auth_redirect_test.dart`, `test/login_screen_test.dart`, `test/register_screen_test.dart`, update `test/welcome_*`

**Produces:** `String? authRedirect({required AsyncValue<Me?> session, required String location})`: loading → `/` (progress indicator route); signed out and not in `{/welcome, /login, /register}` → `/welcome`; signed in and in that set or `/` → `/home`; else null.

Semantics ids: `welcome.login.button`, `welcome.register.button`, `login.email.field`, `login.password.field`, `login.submit.button`, `login.toRegister.button`, `login.error.text`, `register.name.field`, `register.email.field`, `register.password.field`, `register.submit.button`, `register.error.text`, `home.greeting.text`, `home.logout.button`.
Error copy (ID + EN keys): `loginInvalid` (INVALID_CREDENTIALS), `registerFailed` (EMAIL_TAKEN, shown generically), `passwordTooShort`/`passwordTooCommon`/`passwordTooLong`, `emailInvalid`, `nameRequired`, plus existing `errorGeneric` for network. Fields use `AutofillGroup` and `AutofillHints` (email, password, newPassword, name); password `obscureText`.

- [ ] **Step 1: Failing tests:** redirect table (5 rows above); `login shows loginInvalid on INVALID_CREDENTIALS`; `register shows the password field error from VALIDATION_FAILED`; `submit disabled while loading`; `welcome demo signs in and lands on home`; `home logout returns to welcome`. Fake repositories via provider overrides.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4:** `flutter analyze && flutter test && flutter build web --release` → PASS.
- [ ] **Step 5: Commit** `feat(mobile): login, register and session-guarded routes`.

### Task 7: Docs, local demo, review, PR

- [ ] Spec sync (`documentation-and-adrs`): `09-api-contract.md` 9.1/9.3 (Session shape, cookie name/attributes, X-Client required on session endpoints), `15-…` env (JWT_SECRET ≥ 32 bytes, Secure cookie off only in local), `docs/HANDOFF.md` status, `docs/ARCHITECTURE-GUIDE.md` short TKT-03 step, regenerate `docs/SIMPUL-SPEC-v1.0.md` the way TKT-01/02 did.
- [ ] Local demo: set `JWT_SECRET` in `infra/.env`, `make stack-up`; `flutter build web --release --dart-define=API_BASE_URL=http://localhost:18080/api/v1`; serve `build/web` on 5050; in iOS Simulator Safari and Chrome: register → home, reload → still home (cookie restore), logout → welcome, login → home, demo → home.
- [ ] `make lint test` (root) and `make infra-test` green; CI green on the PR (api, mobile incl. staging APK, contract, image).
- [ ] Review: `3-code-audit:mp-code-review` + `antislop-code`; fix findings; owner reviews migration 00002 and refresh rotation line by line.
- [ ] PR `feat: TKT-03 email auth` with TKT-03, FR-AUTH-01/02/04/05/08/09, TC-API-001/002/005.

---

