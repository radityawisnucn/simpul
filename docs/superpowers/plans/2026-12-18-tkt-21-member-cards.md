# TKT-21 Member Cards (backend and contract) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use subagent-driven-development (recommended) or executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Server side of member cards: encrypted storage, `GET/POST /cards`, `PATCH/DELETE /cards/{id}`, BR-40 validation, BR-41 limit, config key, contract and generated Dart client.

**Architecture:** New package `internal/card` (service, validation, AES-256-GCM cipher) in the shape of `internal/envelope`: the service owns a `*pgxpool.Pool`, writes through sqlc queries inside `platform.WithTx`, takes the user-row lock (`LockUserForAccountLimit`) to serialise the limit check. `internal/httpapi/cards.go` maps DTOs only. The contract is edited first and committed together with the regenerated Dart client so the mobile agent can build on it. Cards never touch `internal/ledger`.

**Tech Stack:** Go, gin, oapi-codegen strict server, sqlc (pgx/v5), goose, stdlib `crypto/aes` + `crypto/cipher`. No new dependency.

**Spec:** FR-CRD-01, 03, 05, 06 (`docs/spec/02-requirements.md`), BR-40, BR-41 (`10-business-rules-and-calculations.md`), table `member_cards` (`08-data-schema.md`), `/cards` (`09-api-contract.md`), threat table and data classes (`11-security-and-privacy.md`), `CARD_ENC_KEY` (`15-devops-environments-release.md`), TC-API-036 (`14-qa-strategy.md`).

## Global Constraints

- Contract first: edit `packages/contract/openapi.yaml`, run `make generate`, never edit generated code.
- Every query filters by `user_id`; an id of another user is 404 `NOT_FOUND`.
- Card number: AES-256-GCM, key only from `CARD_ENC_KEY` (32 bytes, base64); never logged, never in an error string, never in `last4` lists beyond the last four characters.
- `member_cards` DDL is exactly spec 8.3 (no `version` column, so PATCH has no `version` and no `VERSION_CONFLICT`).
- BR-41: 50 active cards per user, 25 for demo users, 409 `LIMIT_REACHED`; check under `LockUserForAccountLimit` in the same transaction as the insert.
- Soft delete only (`deleted_at`); deleted cards are invisible (404) and do not count toward the limit.
- Order: `is_favorite DESC, sort_order, created_at, id` (index `ix_cards_user_order`).
- No hard-coded UI strings (server sends codes only). No new dependency.
- Migration number 00012 (00008 to 00010 belong to unmerged branches; renumber on rebase if they merge first).
- Commit messages: Conventional Commits, end with `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`. No push.

## Review Focus

- Stored value must differ from plaintext and two encryptions of one number must differ (nonce) (TC-API-036).
- A ciphertext copied to another card or user row must not decrypt (AAD binds card id and user id).
- Number with surrounding whitespace is trimmed before validation; an all-space number is `REQUIRED`.
- EAN13 with wrong check digit, 12 or 14 digits, or letters; CODE39 lowercase; QR/CODE128 with non-ASCII or 65 characters.
- PATCH that changes only `codeFormat` re-validates the stored number against the new format; PATCH that changes only `cardNumber` validates against the stored format.
- Limit race: two concurrent creates at 49 cards leave 50, not 51.
- Expired demo user holding cards is still purged (FK cascade).
- Plaintext number absent from the access log and from 500 error output.

---

### Task 1: Contract and generated clients

**Files:**
- Modify: `packages/contract/openapi.yaml` (tag `cards`; paths `/cards`, `/cards/{id}`; schemas `MemberCard`, `MemberCardList`, `MemberCardCreate`, `MemberCardUpdate`; param `CardId`; `FieldError.code` text unchanged)
- Generated (via `make generate`): `apps/api/internal/httpapi/api.gen.go`, `packages/api_client_dart/**`

**Interfaces:**
- Produces: operationIds `listCards`, `createCard`, `updateCard`, `deleteCard`; all `security: bearerAuth`, `x-requires-onboarded: true`, `X-Client` param. `MemberCard` = `{id uuid, name, cardNumber, cardNumberLast4, codeFormat enum[QR,CODE128,EAN13,CODE39], color, note nullable, isFavorite, sortOrder int32, createdAt, updatedAt}`. `MemberCardList` = `{items: MemberCard[]}`. Create: required `name`, `cardNumber`; optional `codeFormat` (default QR), `color` (default `#14160F`), `note`. Update: all optional (`name`, `cardNumber`, `codeFormat`, `color`, `note` where `""` clears it, `isFavorite`, `sortOrder`). Responses: list 200, create 201, update 200, delete 204; problems 400 401 403 404 409 as for envelopes.

- [ ] **Step 1: Edit the contract** as above; descriptions state BR-40 per format, the limit, that `cardNumber` is plaintext for the owner only, and that DELETE is a soft delete.
- [ ] **Step 2: Run `make generate` and `make contract-lint`**. Expected: no error. Go build fails only on the missing `ListCards` etc. server methods (fixed in Task 6); add no stubs here, instead keep the commit compiling by generating then adding temporary nothing: the strict server interface is satisfied in Task 6, so commit this task together with a minimal `cards.go` stub returning `errNotImplemented` only if `go build ./...` fails (remove in Task 6).
- [ ] **Step 3: Commit** contract and Dart client alone: `feat(contract): member cards endpoints (TKT-21)`.

### Task 2: Migration and queries

**Files:**
- Create: `apps/api/db/migrations/00012_member_cards.sql` (DDL of spec 8.3 verbatim, goose Up and Down)
- Create: `apps/api/db/queries/cards.sql`
- Generated: `apps/api/internal/store/*`

**Interfaces:**
- Produces sqlc: `InsertCard(id, user_id, name, card_number_enc, card_number_last4, code_format, color, note, sort_order) :one` where `sort_order` is computed inside the statement as one more than the user's highest active order; `ListCards(user_id) :many` ordered as the Global Constraints; `LockCard(user_id, id) :one` active only, `FOR NO KEY UPDATE`; `UpdateCard(...) :one` active only, sets `updated_at = now()`; `DeleteCard(user_id, id) :execrows` sets `deleted_at = now()` where active; `CountActiveCards(user_id) :one`.

- [ ] **Step 1: Write the migration and queries; run `make generate`.**
- [ ] **Step 2: Commit** with Task 3 tests passing is not needed; commit `feat(api): member_cards table and queries`.

### Task 3: BR-40 validation (pure)

**Files:**
- Create: `apps/api/internal/card/validate.go`, `apps/api/internal/card/validate_test.go`

**Interfaces:**
- Produces: `type Fields struct{ Name, Number, Format, Color string; Note *string }`; `func (f *Fields) Validate() error` trims name, number and note (empty note becomes nil), returns `*auth.ValidationError` with field codes `REQUIRED`, `INVALID`, `TOO_LONG` on fields `name` (60), `cardNumber` (64), `codeFormat`, `color`, `note` (140). Constants `FormatQR`, `FormatCode128`, `FormatEAN13`, `FormatCode39`, `DefaultFormat = "QR"`, `DefaultColor = "#14160F"`.

- [ ] **Step 1: Write failing table tests** `TestValidate_*`: EAN13 `4006381333931` valid, `4006381333932` INVALID, 12 and 14 digits INVALID, `40063813339a1` INVALID; CODE39 `ABC-123 $/+%.` valid, `abc` INVALID; QR and CODE128 accept `Hello 123~` and reject `é` and `\x7f`; 64 chars valid, 65 `TOO_LONG`; `"  1234  "` trimmed to `1234`; `"   "` REQUIRED; name 61 runes TOO_LONG; color `#GGGGGG` INVALID; format `PDF417` INVALID; note 141 runes TOO_LONG, `"  "` becomes nil.
- [ ] **Step 2: Run** `cd apps/api && go test ./internal/card/ -run TestValidate` -> FAIL (undefined).
- [ ] **Step 3: Implement** `Fields.Validate`. EAN13 check digit: weights 1,3 alternating over the first 12 digits.
- [ ] **Step 4: Run** -> PASS. **Step 5: Commit** `feat(card): BR-40 validation`.

### Task 4: Cipher (AES-256-GCM)

**Files:**
- Create: `apps/api/internal/card/cipher.go`, `apps/api/internal/card/cipher_test.go`

**Interfaces:**
- Produces: `func NewCipher(key []byte) (*Cipher, error)` (error unless `len(key) == 32`, message never contains key bytes); `func (c *Cipher) Seal(plain string, aad []byte) ([]byte, error)` returns `0x01 || nonce(12) || ciphertext+tag`; `func (c *Cipher) Open(blob, aad []byte) (string, error)`; `ErrDecrypt`.

- [ ] **Step 1: Write failing tests**: round trip; two Seals of one input differ and neither contains the plaintext bytes; Open with other `aad` fails with `ErrDecrypt`; flipped last byte fails; unknown version byte fails; key of 31 and 33 bytes rejected with an error not containing the key.
- [ ] **Step 2: Run** -> FAIL. **Step 3: Implement** with `crypto/aes`, `cipher.NewGCM`, nonce from `crypto/rand`. **Step 4: Run** -> PASS. **Step 5: Commit** `feat(card): AES-256-GCM cipher`.

### Task 5: Service

**Files:**
- Create: `apps/api/internal/card/service.go`, `apps/api/internal/card/errors.go`, `apps/api/internal/card/service_test.go`

**Interfaces:**
- Consumes: Task 2 queries, Task 3 `Fields`, Task 4 `Cipher`.
- Produces: `ErrNotFound`, `ErrLimitReached`; `LimitUser = 50`, `LimitDemo = 25`; `type Card struct{ ID uuid.UUID; Name, Number, Last4, Format, Color string; Note *string; IsFavorite bool; SortOrder int32; CreatedAt, UpdatedAt time.Time }`; `NewService(pool *pgxpool.Pool, c *Cipher) *Service`; `Create(ctx, userID uuid.UUID, in CreateInput) (Card, error)`; `List(ctx, userID) ([]Card, error)`; `Update(ctx, userID, id uuid.UUID, in UpdateInput) (Card, error)`; `Delete(ctx, userID, id uuid.UUID) error`. `CreateInput{Name, Number string; Format, Color *string; Note *string}`; `UpdateInput` all pointers plus `IsFavorite *bool`, `SortOrder *int32`. AAD = card id bytes then user id bytes. Card id generated in Go (`uuid.New`) before the insert.

- [ ] **Step 1: Write failing DB tests** (`testdb.New`; helper `newUser(t, pool, demo)` as in `internal/envelope/service_test.go`): create then raw SQL shows `card_number_enc` is not the plaintext and `card_number_last4` is the last four characters (`"12"` keeps `"12"`); list returns plaintext of own cards only; favorites first, then `sort_order`, new card goes last; update changes only sent fields, `note ""` clears, format-only change re-validates (EAN13 on a QR number -> `VALIDATION_FAILED` on `cardNumber`), number change re-encrypts with a new blob; other user's id on update and delete -> `ErrNotFound`; delete then list omits it, second delete `ErrNotFound`, deleted card frees a limit slot; limit 50 for normal and 25 for demo -> `ErrLimitReached`; 20 concurrent creates at 40 cards with limit leave exactly 50; swapped ciphertext between two rows makes `List` fail rather than return the other number; an error from `Create` with a bad number does not contain the number.
- [ ] **Step 2: Run** `go test ./internal/card/` -> FAIL. **Step 3: Implement** the service (transaction with user lock for Create; row lock `FOR NO KEY UPDATE` is not needed for Update since there is no version, a single `UPDATE ... WHERE user_id AND id AND deleted_at IS NULL` after a `GetCard` read inside one tx). **Step 4: Run** -> PASS. **Step 5: Commit** `feat(card): service with encrypted storage and limit (BR-41)`.

### Task 6: HTTP, config, wiring

**Files:**
- Create: `apps/api/internal/httpapi/cards.go`, `apps/api/internal/httpapi/cards_http_test.go`
- Modify: `apps/api/internal/httpapi/router.go` (`Deps.Cards CardService`), `errors.go` (`card.ErrNotFound` -> 404 `NOT_FOUND`, `card.ErrLimitReached` -> 409 `LIMIT_REACHED`), `apps/api/internal/httpapi/authmw_internal_test.go` (add `/cards` routes to the onboarded list), `apps/api/internal/config/config.go` and `config_test.go` (`CardEncKey []byte`), `apps/api/cmd/api/main.go`, `.env.example`, `infra/docker-compose.yml`, `infra/.env.example`, `infra/test/smoke.env`
- Test: `apps/api/internal/demo/purge_test.go` (cards of a purged demo user disappear)

**Interfaces:**
- Consumes: Task 5 service. Produces: `type CardService interface{ Create; List; Update; Delete }` with the Task 5 signatures; config error `config: CARD_ENC_KEY is required: 32 random bytes, base64 (openssl rand -base64 32)` for empty, bad base64 or wrong length (never echoing the value).

- [ ] **Step 1: Write failing tests**: config (missing, `"short"`, base64 of 31 bytes, valid 32); HTTP (403 `ONBOARDING_REQUIRED` for a fresh user; create 201 returns `cardNumber` and `cardNumberLast4`; bad EAN13 400 `VALIDATION_FAILED` with field `cardNumber` code `INVALID`; foreign id on PATCH and DELETE 404; limit 409 `LIMIT_REACHED`; DELETE 204 then 404; PATCH favorite moves card first; the response body of a failing request and the captured slog output never contain the number); purge test inserts a card for an expired demo user and expects 0 rows after `PurgeExpired`.
- [ ] **Step 2: Run** -> FAIL. **Step 3: Implement** handlers, error mapping, config, `main.go` wiring (`card.NewCipher(cfg.CardEncKey)` before the server starts, fail with its error), compose and env files. **Step 4: Run** `cd apps/api && make lint test` -> PASS. **Step 5: Commit** `feat(api): member card endpoints and CARD_ENC_KEY config`.

### Task 7: Docs

**Files:**
- Modify: `docs/spec/09-api-contract.md` (card payload and rules), `docs/spec/16-delivery-plan-tickets-risks.md` (TKT-21 row: backend done, mobile pending), `docs/spec/18-decision-log-assumptions-backlog.md` (next free D number), `docs/spec/15-devops-environments-release.md` if `CARD_ENC_KEY` wording changes, `docs/HANDOFF.md`, `docs/SIMPUL-SPEC-v1.0.md` is generated and left alone.

- [ ] **Step 1: Update docs.** **Step 2: Commit** `docs: TKT-21 member cards contract and handoff`.

### Task 8: Review

- [ ] Run `3-code-audit:mp-code-review` and `antislop-code` on the diff against `origin/main`; fix real findings; re-run `cd apps/api && make lint test` and `make generate` (no diff left); commit fixes as `refactor(card): review fixes`.
