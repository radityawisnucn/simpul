# TKT-01 Repository and Tooling Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use subagent-driven-development (recommended) or executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A public monorepo where `make generate`, `make lint` and `make test` work, the Go API answers `/health/*` and `POST /auth/demo` from a contract-first OpenAPI file, and a plain Flutter app shows the demo profile in Chrome and in Safari on the iOS Simulator.

**Architecture:** One Go service (Gin + oapi-codegen strict server, pgx + sqlc, goose migrations embedded and run at start) and one Flutter app (Riverpod, go_router, dio, generated dart-dio client). The OpenAPI file in `packages/contract` is the single source for both ends. CI runs per path with GitHub Actions.

**Tech Stack:** Go 1.27, Gin, pgx/v5, sqlc v1.31.1, goose v3.30.2, oapi-codegen v2.9.0, testcontainers-go (PostgreSQL 16), golangci-lint 2.15.0; Flutter 3.41.6 stable, Riverpod, go_router, dio, intl; openapi-generator (dart-dio); Redocly CLI for contract lint.

**Spec:** `docs/spec/` (parts 06, 08, 09, 12.6, 12.7, 14, 15, 16) and the step list in `docs/ARCHITECTURE-GUIDE.md` Fase B.

## Global Constraints

- Contract first: edit `packages/contract/openapi.yaml`, then regenerate. Generated code is committed and never edited by hand (CLAUDE.md, D-10).
- No ORM, no second backend service, no new dependency outside D-01..D-22 without an ADR (CLAUDE.md). `github.com/google/uuid` is already pulled in by oapi-codegen's runtime and is used as the UUID type.
- Layers: handler → service → store. Handlers never import store packages; enforce with depguard (6.5).
- `platform.WithTx(ctx, pool, func(q *store.Queries) error) error`, isolation READ COMMITTED (6.5).
- Base path `/api/v1`, JSON camelCase, errors `application/problem+json` with `type`, `title`, `status`, `detail`, `code`, `requestId` (9.1, D-17).
- `X-Request-Id` accepted or generated, echoed in the response, logs and error bodies (FR-SYS-05). Logs are structured JSON via slog; never log emails, tokens, OTPs, card numbers or passwords.
- Tests use real PostgreSQL 16 through testcontainers-go, never database mocks (D-22, ADR-0002).
- Migrations are incremental per ticket (D-52); the `users` table is created with every column from spec 8.3.
- Flutter: every interactive or asserted widget has `Semantics(identifier: SemanticsIds.x)` with `<screen>.<element>.<kind>` (12.6); no hard-coded UI strings, keys in `app_id.arb` and `app_en.arb`; no `kIsWeb` in UI code, use `PlatformCapabilities` (12.7); plain default widgets only (D-51).
- Local device testing: Chrome and Safari on the iOS Simulator; no Android emulator locally; the APK is still built (D-53).
- Branch `tkt-01-repo-tooling`, Conventional Commits, squash merge (15.4).

## Rulings taken while writing this plan

- **Scope:** spec 16 puts `/health` and `POST /auth/demo` in TKT-02. `ARCHITECTURE-GUIDE.md` (B3–B9) moves their code into TKT-01 and leaves deploy and infra for TKT-02. This plan follows the guide. Cost if wrong: TKT-01 is larger than its "M" estimate.
- **Demo response without tokens:** TKT-01 returns `201 { "user": Me }`. Tokens (D-11) arrive in TKT-03 as added fields, which is not a breaking change. Cost if wrong: one more contract change in TKT-03.
- **`Me.demoExpiresAt`:** added as a nullable field beside the FR-AUTH-08 list, because the guide's B7 test asserts it.
- **Demo display name** is `"Demo"`, locale and currency use the column defaults (`id`, `IDR`, `Asia/Jakarta`). The spec does not name them.
- **Deferred:** the Free Funds envelope at user creation (FR-ENV-01) waits for the envelopes migration; the demo rate limit of 10 per hour per IP (FR-SYS-03) waits for the rate limiter in TKT-03; Swagger UI at `/docs` and `GET /openapi.yaml` (FR-SYS-02) are done here because oapi-codegen embeds the spec for free.
- **New env var `HTTP_ADDR`** (default `:8080`); spec 15.2 lists no listen address.
- **CORS:** a small middleware in `platform` allows `APP_ORIGIN` (local default `http://localhost:5000`), because the web app and API run on different origins. No new dependency.
- **Tool pinning:** oapi-codegen, sqlc and goose run through `go tool` (the `tool` block in `go.mod`), so CI and the laptop use the same versions. golangci-lint is pinned in the CI action and installed with brew locally.

## Review Focus

1. A client sends its own `X-Request-Id` → the same id appears in the response header and in a problem+json body; a missing one is generated (UUID). Test: Task 4 `TestRequestID_*`.
2. `/health/ready` while the database is down → 503 problem+json, not a hang or a 500 panic. Test: Task 5 `TestHealthReady_DatabaseDown`.
3. Unknown route or wrong method → problem+json 404/405 with `requestId`, not Gin's plain text. Test: Task 4 `TestNotFound_IsProblemJSON`.
4. `POST /auth/demo` called twice → two different demo users, both `role=DEMO`, `isDemo=true`, `demoExpiresAt` within 24 h ± 1 min of now. Test: Task 6 `TestPostAuthDemo_TwoCallsTwoUsers`.
5. The app cannot reach the API (server off) → the demo button shows a localized error text, not a crash or a stuck spinner. Test: Task 8 `demo button shows error when API fails`.

---

### Task 1: Git and GitHub repository (B1)

**Blocked on the owner:** decide what to do with `docs/archive/kantong-spec-v0.1.md` and the "SAU/Jamkrindo" mention in `docs/spec/18-decision-log-assumptions-backlog.md` (D-23 row) before the first commit. Public history keeps whatever the first commit contains.

**Files:**
- Create: `.gitignore`, `LICENSE`

- [ ] **Step 1:** `git init -b main` in `~/Coding/simpul`.
- [ ] **Step 2:** `.gitignore` covering Go (`/apps/api/bin/`, `*.test`, `coverage.out`), Flutter (`.dart_tool/`, `build/`, `.flutter-plugins*`, `*.iml`, `android/local.properties`, `android/key.properties`, `*.jks`), macOS (`.DS_Store`), `.env`, `.env.*` except `.env.example`, `.antislop-pixel/`, `.superpowers/`, `spec.tmp`.
- [ ] **Step 3:** `LICENSE` MIT, year 2026, holder = the owner's GitHub name.
- [ ] **Step 4:** Commit `docs/`, `CLAUDE.md`, `README.md`, `.gitignore`, `LICENSE` as `docs: add spec pack v1.0, ADRs and guide`.
- [ ] **Step 5:** `gh repo create simpul --public --source . --push` (owner confirms before this runs; it publishes).
- [ ] **Step 6:** `git switch -c tkt-01-repo-tooling`.

Verify: `gh repo view --json visibility,url` → `PUBLIC`; `git branch --show-current` → `tkt-01-repo-tooling`.

### Task 2: Monorepo folders, root Makefile, local database (B2)

**Files:**
- Create: `Makefile`, `infra/docker-compose.dev.yml`, `.env.example`, `apps/.gitkeep`, `packages/.gitkeep`, `qa/.gitkeep`, `docs/runbooks/.gitkeep`

**Interfaces:**
- Produces: `make help` (default), `make generate`, `make lint`, `make test`, `make dev-db`, `make dev-db-down`. `generate`, `lint` and `test` delegate to `apps/api` and `apps/mobile`; they start as stubs that print `not yet` and are filled by Tasks 4–8.
- Produces: local Postgres at `postgres://simpul:simpul@localhost:5432/simpul?sslmode=disable` (value in `.env.example` as `DATABASE_URL`).

- [ ] **Step 1:** `infra/docker-compose.dev.yml` with one service `postgres` (`postgres:16-alpine`, user/password/db `simpul`, port `5432:5432`, named volume, healthcheck `pg_isready -U simpul`).
- [ ] **Step 2:** Root `Makefile` with the targets above; `help` lists targets with one-line descriptions parsed from `## ` comments.
- [ ] **Step 3:** Verify `make` → prints the six targets; `make dev-db` then `docker compose -f infra/docker-compose.dev.yml exec postgres pg_isready -U simpul` → `accepting connections`.
- [ ] **Step 4:** Commit `chore: add monorepo skeleton and local database`.

### Task 3: First OpenAPI contract (B3)

**Files:**
- Create: `packages/contract/openapi.yaml`, `packages/contract/redocly.yaml`, `packages/contract/package.json` (devDependency `@redocly/cli` pinned to an exact version)

**Interfaces:**
- Produces operationIds and schemas consumed by Tasks 4–8:
  - `GET /health/live` → `getHealthLive`, 200 `{ "status": "ok" }` (`HealthStatus`)
  - `GET /health/ready` → `getHealthReady`, 200 `HealthStatus`, 503 `Problem`
  - `POST /auth/demo` → `postAuthDemo`, 201 `DemoSession { user: Me }`, 429 and 500 `Problem`
  - `Me`: `id` (uuid), `displayName`, `email` (nullable), `role` (enum `USER`, `DEMO`, `ADMIN`), `locale` (enum `id`, `en`), `baseCurrency` (enum `IDR`, `USD`), `timezone`, `incomeFrequency` (nullable enum `DAILY`, `WEEKLY`, `BIWEEKLY`, `MONTHLY`), `incomeAnchor` (nullable date), `ratio` `{ needs, wants, savings }` (integers), `isOnboarded`, `isDemo`, `hasPassword`, `hasGoogle`, `demoExpiresAt` (nullable date-time). All required.
  - `Problem` (RFC 9457): `type`, `title`, `status`, `detail`, `code`, `requestId` required; `errors` optional array of `{ field, code }`.
  - `servers: [{ url: /api/v1 }]`; header parameter `X-Request-Id` documented on responses.

- [ ] **Step 1:** Write the file (OpenAPI 3.0.3).
- [ ] **Step 2:** `cd packages/contract && npm install && npx redocly lint openapi.yaml` → `Woohoo! Your API description is valid.` with 0 warnings (configure `redocly.yaml` with `recommended` rules; fix rather than silence).
- [ ] **Step 3:** Root `make lint` gains `contract-lint`.
- [ ] **Step 4:** Commit `feat(contract): add health and demo endpoints`.

### Task 4: Go module, platform, generated server, live health (B4, B5)

**Files:**
- Create: `apps/api/go.mod`, `apps/api/Makefile`, `apps/api/.golangci.yml`, `apps/api/oapi-codegen.yaml`
- Create: `apps/api/cmd/api/main.go`
- Create: `apps/api/internal/config/config.go`, `config_test.go`
- Create: `apps/api/internal/platform/log.go`, `requestid.go`, `problem.go`, `cors.go`, `platform_test.go`
- Create (generated): `apps/api/internal/httpapi/api.gen.go`
- Create: `apps/api/internal/httpapi/server.go`, `router.go`, `httpapi_test.go`

**Interfaces:**
- Consumes: contract operationIds from Task 3.
- Produces:
  - module `github.com/radityawisnucn/simpul/apps/api`, `go 1.27`, `tool` block with oapi-codegen v2.9.0, sqlc v1.31.1, goose v3.30.2.
  - `config.Load(getenv func(string) string) (config.Config, error)`; `Config{AppEnv, DatabaseURL, HTTPAddr, LogLevel, AppOrigin string}`; `DATABASE_URL` required; `APP_ENV` one of `local|staging|prod`, default `local`; `HTTP_ADDR` default `:8080`; `APP_ORIGIN` default `http://localhost:5000`; `LOG_LEVEL` default `info`.
  - `platform.NewLogger(level string) *slog.Logger` (JSON handler).
  - `platform.RequestID() gin.HandlerFunc`; `platform.RequestIDFrom(ctx context.Context) string`.
  - `platform.WriteProblem(c *gin.Context, status int, code, detail string)`; `type`=`about:blank`, `title`=`http.StatusText(status)`.
  - `platform.CORS(origin string) gin.HandlerFunc` (allows that origin, methods GET/POST/PATCH/DELETE/OPTIONS, headers `Authorization, Content-Type, Idempotency-Key, X-Request-Id, X-Client, X-Requested-With`, exposes `X-Request-Id`, credentials true).
  - `httpapi.NewRouter(deps httpapi.Deps) *gin.Engine`; `Deps{Logger *slog.Logger, AppOrigin string}`. Task 5 adds `Ready func(context.Context) error`, Task 6 adds `Demo DemoStarter`. Until then `getHealthReady` and `postAuthDemo` return a 501 problem with `code:"NOT_IMPLEMENTED"`.
  - Router serves `GET /api/v1/openapi.yaml` (from the embedded spec) and `GET /api/v1/docs` (static Swagger UI page loading `swagger-ui-dist` from a pinned CDN URL).
- oapi-codegen config: `package: httpapi`, `generate: { gin-server: true, strict-server: true, models: true, embedded-spec: true }`, output `internal/httpapi/api.gen.go`, input `../../packages/contract/openapi.yaml`.

- [ ] **Step 1: Write failing tests**
  - `TestLoad_RequiresDatabaseURL`: empty env → error mentions `DATABASE_URL`.
  - `TestLoad_Defaults`: only `DATABASE_URL` set → `AppEnv=="local"`, `HTTPAddr==":8080"`, `AppOrigin=="http://localhost:5000"`, `LogLevel=="info"`.
  - `TestLoad_RejectsUnknownAppEnv`: `APP_ENV=dev` → error.
  - `TestRequestID_EchoesClientValue`: request with `X-Request-Id: abc-123` → response header `abc-123`.
  - `TestRequestID_GeneratesWhenMissing`: response header parses as a UUID.
  - `TestWriteProblem_Shape`: status 400, code `VALIDATION_FAILED` → `Content-Type: application/problem+json`, body has `status:400`, `code`, `title:"Bad Request"`, `requestId` equal to the header.
  - `TestHealthLive_OK`: `GET /api/v1/health/live` → 200 `{"status":"ok"}`.
  - `TestNotFound_IsProblemJSON`: `GET /api/v1/nope` → 404 problem+json with `code:"NOT_FOUND"` and `requestId`; `DELETE /api/v1/health/live` → 405 problem+json `code:"METHOD_NOT_ALLOWED"` (set `HandleMethodNotAllowed = true`).
  - `TestCORS_AllowsAppOrigin`: `OPTIONS` with `Origin: http://localhost:5000` → 204 and `Access-Control-Allow-Origin: http://localhost:5000`; another origin → no allow header.
- [ ] **Step 2:** `cd apps/api && go test ./...` → FAIL (undefined symbols).
- [ ] **Step 3:** `go tool oapi-codegen -config oapi-codegen.yaml ../../packages/contract/openapi.yaml`; implement the functions above; `main.go` wires config → logger → router → `http.Server` with graceful shutdown on SIGINT/SIGTERM via `signal.NotifyContext` and a 10 s `Shutdown` timeout. No database yet.
- [ ] **Step 4:** `go test ./...` → PASS.
- [ ] **Step 5:** `apps/api/Makefile`: `generate` (oapi-codegen, sqlc), `lint` (`golangci-lint run`), `test` (`go test -race ./...`), `run` (`go run ./cmd/api` with `.env` loaded by the shell, not by a library). `.golangci.yml` (v2 format): default linters plus `depguard` rule "handlers and services may not import `internal/store`" scoped to `internal/httpapi/**` and every package except `internal/store`, `internal/platform` and `cmd`. Root `make generate|lint|test` delegate here.
- [ ] **Step 6:** `make generate && git diff --exit-code` → clean on the second run; `make lint` → 0 issues; `curl -i localhost:8080/api/v1/health/live` with the server running → 200 and an `X-Request-Id` header.
- [ ] **Step 7:** Commit `feat(api): add Go module, platform helpers and live health`.

### Task 5: Database pool, first migration, sqlc, ready health (B6)

**Files:**
- Create: `apps/api/db/migrations/00001_users.sql`, `apps/api/db/embed.go`
- Create: `apps/api/db/queries/users.sql`, `apps/api/sqlc.yaml`
- Create (generated): `apps/api/internal/store/*.go`
- Create: `apps/api/internal/platform/db.go`, `apps/api/internal/platform/tx.go`
- Create: `apps/api/internal/testdb/testdb.go`
- Modify: `apps/api/cmd/api/main.go`, `apps/api/internal/httpapi/server.go`
- Test: `apps/api/internal/platform/db_test.go`, `apps/api/internal/httpapi/ready_test.go`

**Interfaces:**
- Produces:
  - `db.Migrations embed.FS` (package `db` at `apps/api/db`).
  - `platform.OpenPool(ctx context.Context, url string) (*pgxpool.Pool, error)` (pings once).
  - `platform.Migrate(ctx context.Context, pool *pgxpool.Pool) error` (goose, dialect postgres, embedded FS, dir `migrations`; uses `stdlib.OpenDBFromPool`).
  - `platform.WithTx(ctx context.Context, pool *pgxpool.Pool, fn func(q *store.Queries) error) error` (READ COMMITTED; rollback on error or panic).
  - `store.Queries` with `CreateDemoUser(ctx, store.CreateDemoUserParams{DisplayName string, DemoExpiresAt time.Time}) (store.User, error)` and `GetUserByID(ctx, id uuid.UUID) (store.User, error)`; sqlc `engine: postgresql`, `sql_package: pgx/v5`, override `uuid` → `github.com/google/uuid.UUID`.
  - `testdb.New(t *testing.T) *pgxpool.Pool`: starts one PostgreSQL 16 container per test binary (`sync.Once` + `TestMain`-free helper), runs `platform.Migrate`, returns a pool; each caller gets a fresh database cloned from a migrated template (`CREATE DATABASE ... TEMPLATE`) so tests stay isolated.
- `00001_users.sql`: `CREATE EXTENSION IF NOT EXISTS citext;` (pgcrypto is not needed on PG16 for `gen_random_uuid()`), the `users` table and `ix_users_demo_expiry` exactly as spec 8.3, and a `-- +goose Down` that drops both.

- [ ] **Step 1: Write failing tests**
  - `TestMigrate_CreatesUsersTable`: after `testdb.New`, `SELECT count(*) FROM information_schema.columns WHERE table_name='users'` → 20.
  - `TestUsers_RejectsBadRatio`: insert with `ratio_needs=55` → check violation (SQLSTATE `23514`).
  - `TestWithTx_RollsBackOnError`: `CreateDemoUser` inside `WithTx`, return an error → user count stays 0.
  - `TestHealthReady_OK`: router with `Ready` = pool ping → 200 `{"status":"ok"}`.
  - `TestHealthReady_DatabaseDown`: `Ready` returns an error → 503 problem+json `code:"NOT_READY"` within 2 s (handler uses a 2 s context timeout).
- [ ] **Step 2:** `go test ./...` → FAIL.
- [ ] **Step 3:** Implement; `main.go`: config → pool → `Migrate` → router with `Ready: pool.Ping` → serve; on shutdown close the pool after the server stops.
- [ ] **Step 4:** `go test -race ./...` → PASS.
- [ ] **Step 5:** `make dev-db && make run` then `curl -s localhost:8080/api/v1/health/ready` → `{"status":"ok"}`; `make generate && git diff --exit-code` → clean.
- [ ] **Step 6:** Commit `feat(api): add users migration, sqlc store and ready health`.

### Task 6: Demo start (B7)

**Files:**
- Create: `apps/api/internal/demo/service.go`, `apps/api/internal/demo/service_test.go`
- Modify: `apps/api/internal/httpapi/server.go`, `apps/api/cmd/api/main.go`
- Test: `apps/api/internal/httpapi/demo_test.go`

**Interfaces:**
- Consumes: `platform.WithTx`, `store.Queries.CreateDemoUser` (Task 5); `httpapi.Deps` (Task 4).
- Produces:
  - `demo.Profile` (plain struct mirroring the `Me` fields, no store types).
  - `demo.NewService(pool *pgxpool.Pool, clock func() time.Time) *demo.Service`; `(*Service).StartDemo(ctx context.Context) (demo.Profile, error)` creates a user with `role='DEMO'`, `is_demo=true`, `display_name='Demo'`, `demo_expires_at = clock() + 24h`.
  - `httpapi.DemoStarter` interface `{ StartDemo(ctx context.Context) (demo.Profile, error) }`, added to `Deps` as `Demo`.
  - Handler `PostAuthDemo` maps `demo.Profile` → `Me`, returns 201 `DemoSession`.

- [ ] **Step 1: Write failing tests**
  - `TestStartDemo_CreatesDemoUser` (fixed clock `2026-12-03T10:00:00Z`): profile `Role=="DEMO"`, `IsDemo`, `!IsOnboarded`, `DisplayName=="Demo"`, `Locale=="id"`, `BaseCurrency=="IDR"`, `Timezone=="Asia/Jakarta"`, ratio 50/30/20, `HasPassword==false`, `HasGoogle==false`, `DemoExpiresAt == 2026-12-04T10:00:00Z`; row exists in `users`.
  - `TestPostAuthDemo_Created`: real router + real service + `testdb` → 201, `Content-Type: application/json`, `user.isDemo==true`, `user.role=="DEMO"`, `user.email==null`, `user.demoExpiresAt` within 24 h ± 1 min of now.
  - `TestPostAuthDemo_TwoCallsTwoUsers`: two calls → two different `user.id`.
  - `TestPostAuthDemo_DatabaseError`: service returns an error → 500 problem+json `code:"INTERNAL"`, body has no SQL text.
- [ ] **Step 2:** `go test ./...` → FAIL.
- [ ] **Step 3:** Implement; wire in `main.go`.
- [ ] **Step 4:** `go test -race ./...` → PASS; `make lint` → 0 issues (depguard proves the handler does not import `store`).
- [ ] **Step 5:** `curl -s -X POST localhost:8080/api/v1/auth/demo | jq .user.role` → `"DEMO"`.
- [ ] **Step 6:** Commit `feat(api): start demo workspace`.

### Task 7: Flutter app skeleton (B8)

**Files:**
- Create: `apps/mobile/` via `flutter create apps/mobile --org id.simpul --project-name simpul --platforms android,web`
- Create: `apps/mobile/lib/main.dart`, `lib/app/app.dart`, `lib/app/router.dart`, `lib/app/config.dart`
- Create: `apps/mobile/lib/core/semantics_ids.dart`, `lib/core/platform_capabilities.dart`
- Create: `apps/mobile/lib/l10n/app_id.arb`, `lib/l10n/app_en.arb`, `apps/mobile/l10n.yaml`
- Create: `apps/mobile/lib/features/welcome/presentation/welcome_screen.dart`
- Modify: `apps/mobile/pubspec.yaml`, `apps/mobile/android/app/build.gradle.kts`
- Test: `apps/mobile/test/welcome_screen_test.dart`, `test/platform_capabilities_test.dart`

**Interfaces:**
- Produces:
  - `AppConfig.fromEnvironment()` reading `--dart-define` `APP_ENV` (default `local`) and `API_BASE_URL` (default `http://localhost:8080/api/v1`).
  - `SemanticsIds.welcomeTryDemoButton = 'welcome.tryDemo.button'`, `SemanticsIds.welcomeDemoNameText = 'welcome.demoName.text'`, `SemanticsIds.welcomeErrorText = 'welcome.error.text'`.
  - `abstract class PlatformCapabilities { bool get canSetBrightness; bool get hasBiometrics; bool get hasLocalNotifications; }` with `PlatformCapabilities.current()` choosing an Android or web implementation (the only place allowed to read `kIsWeb`), values from spec 12.7; exposed through a Riverpod `platformCapabilitiesProvider`.
  - ARB keys: `appTitle` ("Simpul"/"Simpul"), `welcomeTryDemo` ("Coba tanpa akun"/"Try without an account"), `welcomeNotice` ("Pencatat keuangan pribadi. Bukan bank. Tidak ada uang yang berpindah."/"Personal finance tracker. Not a bank. No real money moves."), `errorGeneric` ("Gagal terhubung ke server. Coba lagi."/"Could not reach the server. Try again.").
  - go_router with one route `/` → `WelcomeScreen`.
  - `main.dart` calls `SemanticsBinding.instance.ensureSemantics()` on web (through `PlatformCapabilities`, not `kIsWeb`).
- Packages: `flutter_riverpod`, `go_router`, `dio`, `intl`, `flutter_localizations` (sdk). Exact versions from `flutter pub add` at the time, committed in `pubspec.lock`.
- Android flavors `staging` (`applicationIdSuffix = ".staging"`, app name "Simpul Staging") and `prod`, dimension `env`.

- [ ] **Step 1: Write failing tests**
  - `welcome shows try demo button and notice`: pump `SimpulApp` with locale `id` → finds text `Coba tanpa akun` and the notice; finds a `Semantics` with identifier `welcome.tryDemo.button`.
  - `platform capabilities web`: web implementation → all three getters `false`.
  - `platform capabilities android`: Android implementation → all three `true`.
- [ ] **Step 2:** `cd apps/mobile && flutter test` → FAIL.
- [ ] **Step 3:** Implement with plain Material widgets (no theme customisation).
- [ ] **Step 4:** `dart format --set-exit-if-changed . && flutter analyze && flutter test` → all pass, `No issues found!`.
- [ ] **Step 5:** `flutter build web --release` → `✓ Built build/web`; `flutter build apk --flavor staging --debug` → `✓ Built ...app-staging-debug.apk`.
- [ ] **Step 6:** Open the web build in Chrome and in Safari on the iOS Simulator (serve `build/web` on port 5000) → one plain screen with the button and notice.
- [ ] **Step 7:** Root `make lint|test` delegate to mobile too. Commit `feat(mobile): add Flutter app skeleton`.

### Task 8: Generated Dart client and demo button (B9)

**Files:**
- Create: `packages/contract/openapitools.json` (generator version pinned), generated `packages/api_client_dart/`
- Create: `apps/mobile/lib/features/welcome/data/demo_repository.dart`
- Create: `apps/mobile/lib/features/welcome/presentation/welcome_controller.dart`
- Modify: `welcome_screen.dart`, `pubspec.yaml` (path dependency `simpul_api: { path: ../../packages/api_client_dart }`), root `Makefile` (`generate` runs the Dart generator)
- Test: `apps/mobile/test/welcome_demo_test.dart`

**Interfaces:**
- Consumes: `postAuthDemo` and `Me` from Task 3; `AppConfig.apiBaseUrl` and `SemanticsIds` from Task 7.
- Produces:
  - Generator: `npx @openapitools/openapi-generator-cli generate -g dart-dio -i packages/contract/openapi.yaml -o packages/api_client_dart --additional-properties=pubName=simpul_api`.
  - `abstract class DemoRepository { Future<String> startDemo(); }` returning the display name; `ApiDemoRepository(Dio)` uses the generated client; `demoRepositoryProvider`.
  - `WelcomeController` (Riverpod `AsyncNotifier<String?>`): `null` initially, `startDemo()` → loading → data(name) or error.
  - Screen: button disabled while loading; on data shows the name in `welcome.demoName.text`; on error shows `errorGeneric` in `welcome.error.text`.

- [ ] **Step 1: Write failing tests** (fake `DemoRepository` through a provider override)
  - `demo button shows demo name`: fake returns `Demo` → tap `welcome.tryDemo.button` → text `Demo` under `welcome.demoName.text`.
  - `demo button shows error when API fails`: fake throws `DioException` → text `Gagal terhubung ke server. Coba lagi.` under `welcome.error.text`; no exception escapes the test.
- [ ] **Step 2:** `flutter test` → FAIL.
- [ ] **Step 3:** Generate the client (`make generate`), implement repository, controller and screen changes.
- [ ] **Step 4:** `dart format --set-exit-if-changed . && flutter analyze && flutter test` → pass; `make generate && git diff --exit-code` → clean.
- [ ] **Step 5:** API running locally with `APP_ORIGIN=http://localhost:5000`; serve the web build on port 5000; in Safari on the iOS Simulator tap the button → `Demo` appears. Same in Chrome.
- [ ] **Step 6:** Commit `feat(mobile): call demo start through the generated client`.

### Task 9: CI workflows (B10)

**Files:**
- Create: `.github/workflows/api.yml`, `.github/workflows/mobile.yml`, `.github/workflows/contract.yml`, `.github/pull_request_template.md`

**Interfaces:**
- Consumes: `make generate`, `make lint`, `make test` targets.
- Produces three required checks: `api`, `mobile`, `contract`.

- [ ] **Step 1:** `api.yml`: on PR and push to `main`, paths `apps/api/**`, `packages/contract/**`; `ubuntu-latest`; `actions/setup-go` with `go-version-file: apps/api/go.mod`; `golangci/golangci-lint-action` with `version: v2.15.0`; generate then `git diff --exit-code`; `go test -race ./...` (Docker is available on hosted runners for testcontainers). Permissions `contents: read`. Actions pinned by major tag.
- [ ] **Step 2:** `mobile.yml`: paths `apps/mobile/**`, `packages/**`; `subosito/flutter-action` with `flutter-version: 3.41.6`; `dart format --set-exit-if-changed`, `flutter analyze`, `flutter test`, `flutter build web --release`.
- [ ] **Step 3:** `contract.yml`: paths `packages/contract/**`; `npm ci && npx redocly lint openapi.yaml`. (oasdiff joins once `main` has a contract to compare with.)
- [ ] **Step 4:** PR template with sections TKT, FR, TC, screenshots, checklist from 17.1.
- [ ] **Step 5:** Push the branch and open the PR (`gh pr create`) after the owner says so; all three checks green.
- [ ] **Step 6:** Commit `ci: add api, mobile and contract workflows`.

### Task 10: Close TKT-01 (B11)

- [ ] **Step 1:** Update `CLAUDE.md` "Commands" if any command differs from reality; update `docs/HANDOFF.md` status.
- [ ] **Step 2:** Review with `3-code-audit:mp-code-review` + `antislop-code`; the owner reviews `00001_users.sql`, `platform/tx.go` and `platform/db.go` line by line.
- [ ] **Step 3:** Squash merge to `main` after the owner approves.
