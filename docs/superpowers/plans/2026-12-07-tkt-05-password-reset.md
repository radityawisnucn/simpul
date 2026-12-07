# TKT-05 Password Reset and Account Deletion Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use subagent-driven-development (recommended) or executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** a person who forgot their password gets a 6-digit code by email and sets a new password; a signed-in person can change their password and delete their account with everything in it.

**Architecture:** `internal/mail` holds a `Mailer` interface with a Resend HTTP client (plain `net/http`, no SDK) and a local file mailer. `internal/auth` gains `RequestPasswordReset`, `ResetPassword` and `DeleteAccount`, plus an `audit` helper writing `audit_log` rows inside the same tx. Handlers stay thin. Flutter gets a forgot-password screen (SCR-M04) reached from login, and an "Akun" section on the placeholder Home with change password and delete account.

**Tech stack:** Go (Gin strict server, pgx + sqlc, goose), `net/http` for Resend; Flutter (Riverpod 3, go_router, generated `simpul_api`). No new dependencies.

**Spec:** `docs/spec/02-requirements.md` FR-AUTH-06, FR-AUTH-07, FR-AUTH-10, FR-SYS-03 (OTP part), NFR-OBS-01; `08-data-schema.md` 8.3 (`password_reset_otps`, `audit_log`, purge triggers), 8.6; `09-api-contract.md` 9.2, 9.4 (OTP_INVALID); `10-…` BR-42, BR-43; `11-security-and-privacy.md`; `14-qa-strategy.md` TC-API-006, TC-API-007; `05-…` SCR-M04; ADR-0011, ADR-0015.

**Base:** branch `tkt-05-password-reset` stacked on `tkt-04-google-sign-in` (625ce99), because the delete path for Google-only users and the change-password UI build on TKT-04. Rebase onto `main` after TKT-04 merges.

## Owner decisions (2026-12-07)

1. Mailer interface: Resend over `net/http`; `APP_ENV=local` without `RESEND_API_KEY` uses a file mailer writing `.eml` files to `tmp/mail/` (gitignored). Staging and prod refuse to start without `RESEND_API_KEY` and `MAIL_FROM`.
2. `audit_log` is created now; actions `PASSWORD_RESET`, `PASSWORD_CHANGED`, `ACCOUNT_DELETED`.
3. The hourly OTP cleanup job is TKT-06 (with the job runner); TKT-05 only adds the `DeleteExpiredOTPs` query.
4. Delete for Google-only users needs a fresh Google ID token (TKT-04 is in, so both paths ship here).
5. Plain Flutter screens: SCR-M04 from login; "Akun" section on Home with change password and delete account. Full Settings (SCR-M34) later.
6. Branch from TKT-04 (see Base).

## Global Constraints

- Contract first: edit `packages/contract/openapi.yaml`, run `make generate`, never edit generated code; `make generate` twice gives no diff.
- OTP: 6 digits from `crypto/rand` (000000–999999, zero-padded), valid 10 minutes, at most 5 wrong attempts, at most 3 requests per hour per email; stored only as SHA-256 hex (`char(64)`) of `user_id + ":" + code`. Only the newest unused OTP of a user is checked.
- `POST /auth/password/forgot` answers 202 for every well-formed request: unknown email, demo, rate-limited and mail failure all look the same.
- Wrong, expired, used, locked OTP and unknown email at reset all answer 401 `OTP_INVALID` with the same body.
- A successful reset sets the new Argon2id hash (BR-43), marks the OTP used and revokes every refresh token family of the user.
- Delete account: password users send `password`; Google-only users send `googleIdToken` whose `sub` equals the user's `google_sub` and whose `iat` is at most 5 minutes old. Demo users get 403 `DEMO_RESTRICTED` for delete and password change (BR-42). Deletion is one tx with `SET LOCAL simpul.allow_purge = 'on'` and `DELETE FROM users WHERE id = $1` (cascade).
- `audit_log` rows carry `request_id` from the request context. `ACCOUNT_DELETED` is written with `user_id NULL`, `entity 'user'`, `entity_id` = the deleted id, after the delete, in the same tx.
- Never log emails, OTPs, tokens or passwords (NFR-OBS-01); the file mailer writes files, not log lines.
- `Cache-Control: no-store` on every `/api/v1/auth/*` and `/api/v1/me` response.
- Flutter: plain Material widgets (D-55); every interactive widget has `Semantics(identifier: SemanticsIds.x)` as `screen.element.kind` with kinds from spec 12.6 (button, input, text, item, toggle, tab, sheet); every string in `app_id.arb` and `app_en.arb`; no `kIsWeb`.
- Conventional Commits ending with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Skills: `2-coding:test-driven-development`, `2-coding:ponytail`, `golang-testing`, `golang-database`; end with `3-code-audit:mp-code-review` + `antislop-code`.

## Review Focus

1. **Five wrong codes, then the right one** → all six answer 401 OTP_INVALID; the attempts increment commits even though the call fails; a newly requested OTP then works (TC-API-006). Test: Task 2.
2. **Fourth request within an hour** → still 202, no fourth OTP row, no mail sent. Test: Task 2.
3. **Reset revokes sessions** → a refresh token issued before the reset answers 401 afterwards. Test: Task 2.
4. **Delete leaves other users intact** → after deleting A, A's users/refresh_tokens/password_reset_otps rows are gone and B's rows are unchanged (TC-API-007); a stale access token of A then gets 401 on `/auth/me`. Test: Task 3 and Task 4.
5. **Google-only delete with an old or foreign token** → `iat` older than 5 minutes or a different `sub` gives 401 INVALID_CREDENTIALS and nothing is deleted. Test: Task 3.

---

### Task 1: Schema, mailer and config

**Files:** `apps/api/db/migrations/00003_password_reset_and_audit.sql` (DDL for `password_reset_otps` and `audit_log` copied from spec 8.3, with their indexes); `apps/api/db/queries/otp.sql`, `audit.sql`; `apps/api/internal/mail/mail.go`, `resend.go`, `file.go`, tests; `apps/api/internal/config/config.go` (+ test); `docs/adr/0016-mail-delivery.md`; `.gitignore` (`tmp/`), `.env.example`, `infra/docker-compose.yml`, `infra/test/smoke.env`.

**Produces:**
```go
// package mail
type Message struct{ To, Subject, Text string }
type Mailer interface{ Send(ctx context.Context, m Message) error }
func NewResend(apiKey, from string, client *http.Client) Mailer   // POST https://api.resend.com/emails, Bearer apiKey, JSON {from, to:[...], subject, text}; non-2xx → error without the address in it
func NewFile(dir string) Mailer                                   // writes <dir>/<unix-nanos>.eml, creates dir 0700, files 0600
// config.Config gains ResendAPIKey, MailFrom string
// queries: CreateOTP, GetLatestOTPForUpdate(user_id), IncrementOTPAttempts(id, user_id), MarkOTPUsed(id, user_id),
//          CountOTPsSince(user_id, since), DeleteExpiredOTPs(before), InsertAudit(user_id?, action, entity?, entity_id?, meta?, request_id?),
//          RevokeAllUserRefresh(user_id, revoked_at), DeleteUser(id)
```
ADR-0016: Resend over plain HTTP (no SDK), file mailer for local, SMTP relay rejected (D-20 alternative). Config: `RESEND_API_KEY` and `MAIL_FROM` required unless `APP_ENV=local`.

- [ ] **Step 1: Failing tests:** `resend sends bearer and json to the endpoint` (httptest server: method POST, path `/emails`, `Authorization: Bearer k`, body has from/to/subject/text); `resend non-2xx is an error and the error text has no recipient`; `file mailer writes one .eml with To, Subject and body`; config: `staging without RESEND_API_KEY → error`, `staging without MAIL_FROM → error`, `local without both → ok`; a migration test that inserts and deletes an OTP and an audit row.
- [ ] **Step 2–4:** FAIL → implement (`make generate` for sqlc) → `cd apps/api && make lint test` PASS.
- [ ] **Step 5: Commit** `feat(api): otp and audit tables, mailer (ADR-0016)`.

### Task 2: Request and reset password

**Files:** `apps/api/internal/auth/reset.go`, `reset_test.go`, `audit.go`, `errors.go` (+ `ErrOTPInvalid`), `service.go` (+ `WithMailer`), `apps/api/internal/auth/mailtext.go` (ID and EN text).

**Interfaces:**
- Consumes: Task 1 queries and `mail.Mailer`.
- Produces:
```go
func (s *Service) WithMailer(m mail.Mailer) *Service
func (s *Service) RequestPasswordReset(ctx context.Context, email string) error  // nil for unknown, demo, rate-limited, mail failure (mail failure logged without address); error only for invalid email (ValidationError{email INVALID}) or DB failure
func (s *Service) ResetPassword(ctx context.Context, email, code, newPassword string) error // ErrOTPInvalid | ValidationError{newPassword …} | wrapped DB error
func writeAudit(ctx context.Context, q *store.Queries, userID *uuid.UUID, action, entity string, entityID *uuid.UUID) error // request id via platform request-id helper
```
Mail: subject ID "Kode reset password Simpul" / EN "Your Simpul password reset code"; text names the code and "berlaku 10 menit" / "valid for 10 minutes"; language from `users.locale`. Mail is sent after the tx commits. Rate limit: `CountOTPsSince(user, now-1h) >= 3` → return nil without creating a row. ResetPassword validates the password first, then in one tx: user by email (none → ErrOTPInvalid), newest OTP FOR UPDATE; missing, used, expired or `attempts >= 5` → ErrOTPInvalid; wrong code → increment attempts, commit, ErrOTPInvalid (commit-then-error as in `Refresh`); right code → update hash, mark used, `RevokeAllUserRefresh`, audit `PASSWORD_RESET`. Compare hashes with `subtle.ConstantTimeCompare`. SetPassword (TKT-04) also writes audit `PASSWORD_CHANGED`.

- [ ] **Step 1: Failing tests** (fake Mailer recording messages; injected clock): `request sends one mail with a 6-digit code in the user's locale`; `unknown email sends nothing and returns nil`; `fourth request in an hour creates no row and sends nothing`; `TestReset_FiveWrongThenRight` (TC-API-006: 5× ErrOTPInvalid, 6th with the right code ErrOTPInvalid, new request + its code succeeds); `expired after 10 minutes`; `used code cannot be reused`; `reset revokes refresh tokens issued before` (Refresh → ErrUnauthenticated); `reset then Login with new password succeeds`; `weak new password → ValidationError newPassword TOO_SHORT`; `audit row PASSWORD_RESET with request id`; `SetPassword writes PASSWORD_CHANGED`.
- [ ] **Step 2–4:** FAIL → implement → `make lint test` PASS.
- [ ] **Step 5: Commit** `feat(auth): password reset by email OTP`.

### Task 3: Delete account

**Files:** `apps/api/internal/auth/delete.go`, `delete_test.go`, `google.go` (`GoogleIdentity` gains `IssuedAt time.Time`).

**Produces:**
```go
type DeleteInput struct{ Password, GoogleIDToken *string }
func (s *Service) DeleteAccount(ctx context.Context, userID uuid.UUID, in DeleteInput) error
// ErrDemoRestricted | ValidationError{password REQUIRED} (password user without password) | ValidationError{googleIdToken REQUIRED} (Google-only without token) | ErrInvalidCredentials | ErrUnauthenticated (user gone)
const googleReauthMaxAge = 5 * time.Minute
```
Users with a password must send the password, even if they also have Google. In one tx: `SET LOCAL simpul.allow_purge = 'on'`, `DeleteUser`, audit `ACCOUNT_DELETED` with `user_id NULL`.

- [ ] **Step 1: Failing tests:** `TestDelete_RemovesOnlyThatUser` (TC-API-007: two users each with refresh tokens and an OTP; delete A; A's rows in users, refresh_tokens, password_reset_otps are 0; B's counts unchanged; one ACCOUNT_DELETED audit row with user_id NULL and entity_id = A); `wrong password → ErrInvalidCredentials, user kept`; `missing password → ValidationError password REQUIRED`; `demo → ErrDemoRestricted`; `Google-only with fresh token of its sub → deleted`; `Google-only token 6 minutes old → ErrInvalidCredentials`; `Google-only token with other sub → ErrInvalidCredentials`; verifier test: `IssuedAt` is set from `iat`.
- [ ] **Step 2–4:** FAIL → implement → `make lint test` PASS.
- [ ] **Step 5: Commit** `feat(auth): delete account with purge`.

### Task 4: Contract, handlers, wiring

**Files:** `packages/contract/openapi.yaml` (`POST /auth/password/forgot` body `{email}` → 202 / 400; `POST /auth/password/reset` body `{email, code, newPassword}` → 204 / 400 / 401; `DELETE /me` bearer, `XClient` header, body `{password?, googleIdToken?}` → 204 (+ `Set-Cookie` clearing `simpul_refresh` for web) / 400 / 401 / 403), regenerate; `apps/api/internal/httpapi/auth.go` or new `account.go`, `errors.go` (ErrOTPInvalid → 401 `OTP_INVALID`), tests; `apps/api/cmd/api/main.go` (mailer choice: Resend when the key is set, else `mail.NewFile("tmp/mail")` in local); `authmw.go` if `no-store` must also cover `/me`.

- [ ] **Step 1: Failing tests:** `forgot answers 202 for known and unknown email with identical bodies`; `forgot with malformed email → 400`; `reset wrong code → 401 OTP_INVALID`, `reset ok → 204 and login works`; `DELETE /me web → 204, Set-Cookie clears simpul_refresh, then GET /auth/me with the old access token → 401`; `DELETE /me demo → 403 DEMO_RESTRICTED`; `no-store on forgot, reset and DELETE /me`.
- [ ] **Step 2–4:** FAIL → implement → `make lint test`, `make infra-test` PASS.
- [ ] **Step 5: Commit** `feat(api): forgot, reset and delete account endpoints`.

### Task 5: Flutter forgot password and account section

**Files:** `apps/mobile/lib/features/auth/presentation/forgot_password_screen.dart` + controller; `lib/app/router.dart` (route `/forgot-password`, public); login screen link; `lib/features/home/presentation/` change-password form (replaces the set-password-only form: current password field shown when `hasPassword`) and delete-account section with a confirm dialog; `AuthRepository.requestReset(email)`, `resetPassword(email, code, newPassword)`, `deleteAccount({String? password, String? googleIdToken})`; semantics ids and ARB keys.

**Semantics ids:** `login.forgotPassword.button`, `forgotPassword.email.input`, `forgotPassword.send.button`, `forgotPassword.code.input`, `forgotPassword.newPassword.input`, `forgotPassword.reset.button`, `forgotPassword.error.text`, `home.currentPassword.input`, `home.deleteAccount.button`, `home.deletePassword.input`, `home.deleteConfirm.button`.

Flow: email → "Kirim kode" → always moves to step 2 with "Jika email terdaftar, kode sudah dikirim" (no enumeration) → code + new password → success returns to login with a "password diperbarui" message. OTP_INVALID shows one generic message. Delete: dialog asks for the password (password users) or shows the Google button (Google-only, reusing TKT-04's `GoogleAuth` id token stream); success clears the session and lands on welcome. Demo users see neither change password nor delete (BR-42).

- [ ] **Step 1: Failing tests:** `forgot flow moves to code step for any email`; `wrong code shows the generic error`; `reset success returns to login with the message`; `change password sends currentPassword when the user has one`; `delete with password lands on welcome and clears tokens`; `demo user sees no change password and no delete`.
- [ ] **Step 2–4:** FAIL → implement → `flutter analyze && flutter test && flutter build web --release` PASS.
- [ ] **Step 5: Commit** `feat(mobile): forgot password, change password and delete account`.

### Task 6: Docs, local walkthrough, review

- [ ] Docs: `09-api-contract.md` 9.3 shapes for forgot/reset/delete and OTP_INVALID; `15-…` `RESEND_API_KEY`, `MAIL_FROM` required outside local and the local `tmp/mail` mailer; `docs/runbooks/resend.md` (owner steps: Resend account, verified sender domain later in TKT-02D, API key in `.env`); HANDOFF and CLAUDE.md status; regenerate the single-file spec.
- [ ] Local walkthrough against `make dev-db` + `make run`: forgot → read the code from `tmp/mail/*.eml` → reset → login; change password; delete account → login fails.
- [ ] `make lint test`, `make infra-test`; review with `mp-code-review` + `antislop-code`; owner reviews the purge transaction and OTP logic line by line.
- [ ] PR `feat: TKT-05 password reset and account deletion` with TKT-05, FR-AUTH-06/07/10, TC-API-006/007 (after the TKT-04 PR).
