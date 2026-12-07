# TKT-04 Google Sign-In Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use subagent-driven-development (recommended) or executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

Written 2026-12-04 as Part 2 of the TKT-03 plan; copied here 2026-12-07 when execution started. Changes on copy: the ADR is **ADR-0015** (ADR-0014 is now the design-system ADR); the branch `tkt-04-google-sign-in` is already cut from `origin/main` (d89a347), so Task 0 is done.

**Spec:** `docs/spec/02-requirements.md` (FR-AUTH-03, FR-AUTH-10, NFR-OBS-01), `09-api-contract.md` (9.2, 9.4), `11-security-and-privacy.md` (forged Google token row), `14-qa-strategy.md` TC-API-003/004, `10-business-rules-and-calculations.md` BR-42 (demo restrictions), ADR-0011, ADR-0013.

**Tech stack:** Go (Gin strict server from oapi-codegen, pgx + sqlc), `github.com/coreos/go-oidc/v3` (+ `github.com/go-jose/go-jose/v4` for test tokens); Flutter (Riverpod 3, go_router, dio, generated `simpul_api`), `google_sign_in` 7 + `google_sign_in_web`. Dependencies approved by the owner on 2026-12-04; ADR-0015 records them.

## Global Constraints


- Contract first: edit `packages/contract/openapi.yaml`, run `make generate` (Go + Dart), never edit generated code. `make generate` twice gives no diff.
- Every new dependency gets an ADR before the code (ADR-0015 in TKT-04).
- Access token: HS256 JWT, 15 minutes. Refresh token: 256-bit random, stored as SHA-256 hex (`char(64)`), 30 days, rotated on every use; reuse of a rotated token revokes the whole family (ADR-0011, FR-AUTH-04).
- Argon2id m = 64 MiB (65536 KiB), t = 3, p = 2 (BR-43, A-15). Password ≥ 10 characters (runes), not in the common list. Email trimmed and lower-cased.
- Web: refresh token only in cookie `simpul_refresh`, `HttpOnly; SameSite=Strict; Path=/api/v1/auth`, `Secure` unless `APP_ENV=local`; access token in memory only. Android: both tokens in the body, refresh token in `flutter_secure_storage`.
- Cookie endpoints (`/auth/refresh`, `/auth/logout`) with `X-Client: web` require `X-Requested-With: simpul` and `Origin` == `APP_ORIGIN`, else 403 FORBIDDEN.
- Login failures are generic: unknown email and wrong password give identical 401 INVALID_CREDENTIALS bodies (except `requestId`).
- Never log passwords, tokens, emails (NFR-OBS-01). Errors are problem+json with stable `code`; 500 never leaks causes.
- `Cache-Control: no-store` on every `/api/v1/auth/*` response.
- Flutter: plain Material widgets only (D-51); every interactive widget has `Semantics(identifier: SemanticsIds.x)` as `screen.element.kind`; every string in both `app_id.arb` and `app_en.arb`; no `kIsWeb` outside `PlatformCapabilities` (conditional imports allowed in `lib/core`).
- Branch `tkt-04-google-sign-in` (already created); Conventional Commits ending with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Skills while executing: `2-coding:test-driven-development`, `2-coding:ponytail`, `golang-testing`, `golang-database`, `golang-concurrency` (refresh locking), `flutter-apply-architecture-best-practices`, `flutter-setup-declarative-routing`; end with `3-code-audit:mp-code-review` + `antislop-code`.

- Product screens stay plain Material widgets (D-55); no design-system components from the unmerged `tkt-00-design-system` branch.

---

# Part 2 — TKT-04 Google Sign-In

**Goal:** Google sign-in on web (and Android build), automatic linking to an existing email account, and setting a password for Google-only users.

**Architecture:** a `GoogleVerifier` in `internal/auth` checks Google ID tokens with go-oidc against Google's JWKS and our client IDs; `Service.GoogleSignIn` finds by `google_sub`, else links by verified email, else creates the user, then issues the same `Session` as TKT-03. `POST /auth/password/change` serves both "set" (no password yet) and "change" (current required). Flutter uses `google_sign_in` 7: `renderButton` on web, `authenticate()` where supported.

**Prerequisite (owner, before Task 3):** Google Cloud project, OAuth consent screen (External, Testing, own account as test user), OAuth **Web** client ID with authorized JavaScript origin `http://localhost:5050`. Put it in `.env` as `GOOGLE_CLIENT_IDS=<web id>` and pass `--dart-define=GOOGLE_WEB_CLIENT_ID=<web id>`. The Android client ID (package `id.simpul.simpul.staging` + keystore SHA-1) is registered in TKT-02D when a phone test happens. Client IDs are not secrets, but stay in `.env`, not git.

## Review Focus (TKT-04)

1. **Issuer in both forms** (`accounts.google.com` and `https://accounts.google.com`) accepted; anything else rejected. Test: Task 1.
2. **Email already linked to a different Google account** → 401 INVALID_CREDENTIALS, no overwrite of `google_sub`. Test: Task 2.
3. **Two first sign-ins with the same new Google account at once** → one user, both get sessions (retry lookup after unique violation). Test: Task 2.
4. **Google-only user tries email login** → generic 401 (TKT-03 path) until they set a password; after setting it, email login works. Test: Task 2/3.
5. **Demo user calls password change** → 403 DEMO_RESTRICTED (BR-42). Test: Task 3.

### Task 1: ADR-0015 and Google ID token verifier

**Files:** `docs/adr/0015-google-sign-in-libraries.md` (go-oidc v3; google_sign_in + google_sign_in_web; alternatives: `google.golang.org/api/idtoken` (large tree), hand-rolled JWKS); `apps/api/internal/auth/google.go`; test `google_test.go`.

**Produces:**
```go
type GoogleIdentity struct{ Sub, Email, Name string }
type GoogleVerifier interface{ Verify(ctx context.Context, idToken string) (GoogleIdentity, error) }
func NewGoogleVerifier(clientIDs []string, keys oidc.KeySet) GoogleVerifier // prod keys: oidc.NewRemoteKeySet(ctx, "https://www.googleapis.com/oauth2/v3/certs")
```
Uses `oidc.NewVerifier` with `SkipClientIDCheck` and `SkipIssuerCheck`, then checks issuer ∈ both forms, any `aud` ∈ clientIDs, `email_verified == true`, non-empty email (lower-cased). Every failure → `ErrInvalidCredentials`. Empty clientIDs → every token rejected.

- [ ] **Step 1: Failing tests** with a local RSA key, `oidc.StaticKeySet`, tokens signed by go-jose: `valid` (both issuer forms), `wrong audience`, `unverified email`, `expired`, `other issuer`, `signed by another key` → last five `ErrInvalidCredentials` (TC-API-003).
- [ ] **Step 2–4:** run FAIL → implement → `go test ./internal/auth/...` PASS. **Step 5: Commit** `feat(auth): verify Google ID tokens (ADR-0015)`.

### Task 2: GoogleSignIn and SetPassword service

**Files:** `apps/api/db/queries/auth.sql` (+ `GetUserByGoogleSub`, `LinkGoogleSub(id, google_sub)` with `WHERE google_sub IS NULL`, `CreateGoogleUser(email, google_sub, display_name)`, `UpdatePasswordHash(id, password_hash)`), `internal/auth/service.go`, `errors.go` (+ `ErrDemoRestricted`), tests.

**Produces:**
```go
func (s *Service) WithGoogle(v GoogleVerifier) *Service // or a NewService parameter; pick one and use it in main
func (s *Service) GoogleSignIn(ctx, idToken string, c Client, ua string) (Session, error)
func (s *Service) SetPassword(ctx, userID uuid.UUID, current *string, newPassword string) error
```
Rules: by sub → sign in; else by email: `google_sub` NULL → link, set to another sub → ErrInvalidCredentials; else create with `display_name` = `Name` trimmed to 60 runes, falling back to the email local part. Unique violation on create → look up again once. SetPassword: demo → ErrDemoRestricted; has password and `current` nil → `ValidationError{currentPassword: REQUIRED}`; wrong current → ErrInvalidCredentials; `PasswordProblem` → `ValidationError{newPassword: …}`.

- [ ] **Step 1: Failing tests** (fake verifier): `new Google user is created with hasGoogle, no password`; `TestGoogle_LinksExistingEmailUser` (TC-API-004: same id, `google_sub` set); `email linked to other sub → ErrInvalidCredentials`; `concurrent first sign-in → same user id`; `SetPassword for Google-only user, then Login succeeds`; `SetPassword requires current when user has one`; `wrong current → ErrInvalidCredentials`; `demo → ErrDemoRestricted`.
- [ ] **Step 2–4:** FAIL → implement → PASS. **Step 5: Commit** `feat(auth): Google sign-in with automatic linking and set password`.

### Task 3: Contract, handlers, config

**Files:** `openapi.yaml` (`POST /auth/google` with `XClientRequired`, body `{idToken}` → 200 Session / 401; `POST /auth/password/change` bearer, body `{currentPassword?, newPassword}` → 204 / 400 / 401 / 403), regenerate; `httpapi/auth.go`, `errors.go` (ErrDemoRestricted → 403 DEMO_RESTRICTED); `config.go` (`GOOGLE_CLIENT_IDS` comma list, trimmed, empty entries dropped, required outside local); `main.go`; compose env `GOOGLE_CLIENT_IDS: ${GOOGLE_CLIENT_IDS:-}`; `smoke.env` placeholder id; `.env.example` empty with comment.

- [ ] **Step 1: Failing tests:** `google web sets cookie, android returns refreshToken`; `google bad token → 401 INVALID_CREDENTIALS`; `password change: demo 403 DEMO_RESTRICTED, Google-only 204 then login 200, missing current 400 with errors[currentPassword REQUIRED]`; config: staging without `GOOGLE_CLIENT_IDS` → error, `" a , ,b "` → `[a b]`.
- [ ] **Step 2–4:** FAIL → implement → `make lint test`, `make infra-test` PASS. **Step 5: Commit** `feat(api): Google sign-in and password change endpoints`.

### Task 4: Flutter Google button and set password

**Files:** `pubspec.yaml` (`google_sign_in`, `google_sign_in_web`); `lib/app/config.dart` (+ `googleWebClientId` from `GOOGLE_WEB_CLIENT_ID`, default empty); create `lib/features/auth/data/google_auth.dart`, `lib/features/auth/presentation/google_button.dart` with conditional `_web.dart` (`renderButton()` from `google_sign_in_web/web_only.dart`) and `_io.dart` (`FilledButton` → `authenticate()` when `supportsAuthenticate()`); `AuthRepository.signInWithGoogle(String idToken)` and `setPassword({String? current, required String newPassword})`; login and register screens show the button; home shows a set-password form when `!user.hasPassword`; semantics ids `login.google.button`, `register.google.button`, `home.newPassword.input`, `home.setPassword.button`, `home.passwordSaved.text`; ARB keys.

**Produces:**
```dart
abstract interface class GoogleAuth { Future<void> init(); Stream<String> get idTokens; bool get canAuthenticate; Future<void> authenticate(); }
```
`init` calls `GoogleSignIn.instance.initialize(clientId: <web id on web>, serverClientId: <web id>)`; `idTokens` maps `authenticationEvents` sign-in events to `user.authentication.idToken`. A controller listens to `idTokens` and calls `signInWithGoogle` → `SessionController.signedIn`. Button hidden when `googleWebClientId` is empty.

- [ ] **Step 1: Failing tests:** `a Google id token signs in and lands on home` (fake GoogleAuth stream); `google button hidden without client id`; `set password form only when hasPassword is false`; `set password success shows passwordSaved`.
- [ ] **Step 2–4:** FAIL → implement → `flutter analyze && flutter test && flutter build web --release && flutter build apk --flavor staging --debug` PASS. **Step 5: Commit** `feat(mobile): Google sign-in button and set password`.

### Task 5: Docs, local demo, review, PR

- [ ] Docs: `09-api-contract.md` (google + password change shapes), `15-…` (GOOGLE_CLIENT_IDS rules, local web origin), new `docs/runbooks/google-oauth.md` (owner steps above, plus staging/prod origins and Android SHA-1 for TKT-02D), HANDOFF, regenerate the single-file spec.
- [ ] Local demo in Chrome and iOS Simulator Safari against `make stack-up`: Google sign-in → home; with an email account from TKT-03 using the same Gmail → same user, `hasGoogle` true; new Google account → set password → logout → email login works.
- [ ] `make lint test`, `make infra-test`, CI green (APK builds). Review with `mp-code-review` + `antislop-code`; owner reviews linking logic.
- [ ] PR `feat: TKT-04 Google Sign-In` with TKT-04, FR-AUTH-03/10, TC-API-003/004.

---

