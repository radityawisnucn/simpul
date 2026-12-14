# TKT-08 Accounts (Wallet and Pocket) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship the accounts API for the first domain table: create (Wallet or Pocket), list grouped by institution, detail, update (including the budgeted toggle), archive, the "onboarded" route guard, and the demo limit of 20 accounts (BR-41).

**Architecture:** New migration `00004_accounts.sql` creates `accounts` exactly as spec 08 now reads (ADR-0020 accepted, D-69): `parent_account_id` with a composite self foreign key that keeps owner, currency and budgeted flag equal to the Wallet's. A new `internal/account` service owns all rules (every method filters by `user_id`, runs in `platform.WithTx`, locks account rows in ascending id order, and serialises the limit check with `LockUserForUpdate`). The HTTP layer only maps DTOs. A contract extension `x-requires-onboarded: true` drives a middleware, so every later domain ticket gets the 403 `ONBOARDING_REQUIRED` guard by marking its operations.

**Tech Stack:** Go (gin, pgx, sqlc, goose, oapi-codegen strict server). No new dependency, so no ADR.

**Spec:** `docs/spec/02-requirements.md` FR-ACC-01 to FR-ACC-08; `03-domain-glossary.md`; `08-data-schema.md` 8.3 (accounts DDL, rules paragraph), 8.4 (INV-3, INV-7, INV-9); `09-api-contract.md` 9.2 (accounts rows), 9.3 (accounts payloads), 9.4 (error codes); `10-business-rules-and-calculations.md` BR-03, BR-11, BR-12, BR-41, BR-42, BR-48; `14-qa-strategy.md` TC-API-008, TC-API-011, TC-API-025; `16-delivery-plan-tickets-risks.md` TKT-08; `18-…` D-69; `docs/adr/0020-…` (Accepted).

## Context: what already exists

- Tables: only `users`, `refresh_tokens`, password reset and `audit_log` (migrations 00001 to 00003). `users` has `base_currency`, `is_demo`, `is_onboarded`. Nothing sets `is_onboarded` yet (TKT-07), so real users reach 403 on these routes until then; tests set it by SQL.
- `store.Queries.LockUserForUpdate(ctx, id)` and `GetUserByID` exist (`db/queries/users.sql`). `platform.WithTx(ctx, pool, func(q *store.Queries) error)` exists.
- Route protection pattern: contract `security: [bearerAuth: []]` is read by `bearerRoutesOf` in `internal/httpapi/authmw.go`; `requireUser` sets `userIDFrom(ctx)`. Errors map in `internal/httpapi/errors.go` (`handlerError`), validation errors are `auth.ValidationError{Fields []auth.FieldError{Field, Code}}` (codes seen: `REQUIRED`, `INVALID`, `TOO_LONG`, `TOO_SHORT`); reuse them, do not move them.
- `internal/testdb.New(t)` gives a migrated database per test; `internal/httpapi/auth_test.go` has `newAuthEnv`, `send` and friends.
- Generated, never hand-edited: `internal/httpapi/api.gen.go`, `internal/store/*.sql.go`, `internal/store/models.go`, `packages/api_client_dart/**`.

## Global Constraints

- Money: `balance_minor bigint`, JSON `{ "amountMinor": int64, "currency": "IDR"|"USD" }`. Never float64.
- Limits (BR-41): **40** active accounts per user, **20** for demo users. Wallets and Pockets both count. Over the limit: 409 `LIMIT_REACHED`. The check runs after `LockUserForUpdate`.
- Pockets (BR-48): one level; parent active, owned, balance 0; type, institution and currency and `is_budgeted` copied from the Wallet; Wallet balance in responses = sum of its active Pockets when it has any; archiving a Wallet archives its Pockets in the same transaction.
- BR-11: a budgeted account's currency equals the user's base currency, else 400 `CURRENCY_MISMATCH`; `isBudgeted` changes only at balance 0, else 409 `ACCOUNT_NOT_EMPTY`.
- Every query filters by `user_id`; an id of another user answers 404 `NOT_FOUND`, never 403 or 409.
- Locking (ADR-0006, BR-02): any operation that reads a balance to decide takes `SELECT … FOR UPDATE` on the involved account rows in ascending id order (`LockAccountTree`). Cells are not involved yet.
- Contract first: edit `packages/contract/openapi.yaml`, then `make -C apps/api generate`. Never edit generated code. Codes and shapes exactly as in spec 09 (9.3 accounts block, 9.4 table); add nothing to 9.4.
- Name rules: trimmed, 1 to 40 characters (runes); institution name 1 to 60; institution code at most 40 (catalog check is TKT-07); color `^#[0-9A-Fa-f]{6}$`, default `#1F6FEB` (a Pocket defaults to its Wallet's color).
- No new dependency, no ORM, no log of names, emails or tokens (log counts and ids only if at all).
- Plain Flutter widgets only (D-51), every string in `app_id.arb` and `app_en.arb`, `Semantics(identifier: SemanticsIds.x)` on interactive widgets, no `kIsWeb` in UI (Task 9 only).
- Branch `tkt-08-accounts`. Conventional Commits, each ending with the two attribution lines from the session. Stage files by explicit path: the uncommitted local patch of `apps/api/Makefile` and `apps/api/internal/testdb/testdb.go` (see Environment) must never be committed, because PR #9 owns that change.
- Documentation is already done on this branch (ADR-0020 Accepted, spec 02/03/08/09/10/16/18, single-file spec). If a task finds the spec wrong, fix the spec in that task's commit and regenerate `docs/SIMPUL-SPEC-v1.0.md` with its header command.

## Environment (this session's container)

No Docker daemon, no Flutter, no Dart. Postgres 16 runs locally; tests use it through the `SIMPUL_TEST_PG_URL` fallback that lives in PR #9 and is applied here as an uncommitted working-tree patch:

```bash
export SIMPUL_TEST_PG_URL='postgres://simpul@localhost:5434/postgres?sslmode=disable'
cd apps/api && go test -race ./...
```

If the server is down: `su postgres -c "/usr/lib/postgresql/16/bin/pg_ctl -D /var/lib/simpul-test-pg -o '-p 5434 -k /tmp' -l /var/lib/simpul-test-pg/log -w start"`. If the patch is missing: `git diff origin/main origin/tkt-06-demo-workspace -- apps/api/internal/testdb apps/api/Makefile | git apply`. `make -C apps/api generate` (oapi-codegen, sqlc) works here; the Dart client (`make generate` at the root) does not, and is the owner's step.

## Review Focus

1. **Two creates at the limit.** A demo user with 19 active accounts sends two creates at once: exactly one gets 201, the other 409 `LIMIT_REACHED`; the count never passes 20. (Task 3, `TestCreate_ConcurrentAtLimit`)
2. **Foreign ids.** User B gets 404 `NOT_FOUND` on GET, PATCH, archive, and on POST with `parentAccountId` of user A's Wallet, for Wallet and Pocket ids alike, and A's data is unchanged. (Tasks 3 to 7)
3. **Archive racing a balance change.** The ledger (TKT-10) will change balances under the account row lock; archive and the budgeted toggle must wait for that lock and judge the balance after it. A held row lock blocks archive until released, and a balance that became non-zero then yields 409 `ACCOUNT_NOT_EMPTY`. (Task 6, `TestArchive_WaitsForRowLock`)
4. **Deleting a user who has Pockets.** Account deletion (TKT-05) and the demo purge (TKT-06) delete `users` rows; the self-referencing composite foreign key must not block that. (Task 1, `TestAccountsSchema_DeleteUserWithPockets`)
5. **Stale and simultaneous edits.** PATCH with an old `version` changes nothing and answers 409 `VERSION_CONFLICT`; two PATCHes with the same version: one 200, one 409. Editing an archived account answers 409 `ARCHIVED`. (Task 5)

---

### Task 1: Migration, queries and schema tests

**Files:**
- Create: `apps/api/db/migrations/00004_accounts.sql`
- Create: `apps/api/db/queries/accounts.sql`
- Generated (run `make -C apps/api generate`, commit the output): `apps/api/internal/store/accounts.sql.go`, `apps/api/internal/store/models.go`
- Test: `apps/api/internal/store/accounts_schema_test.go` (package `store_test`, raw SQL on `testdb.New(t)`)

**Interfaces:**
- Produces: table `accounts` identical to the spec 08 DDL (columns, CHECKs, `UNIQUE (id, user_id, currency, is_budgeted)`, composite FK with `ON UPDATE CASCADE`, indexes `ux_accounts_user_name`, `ux_accounts_pocket_name`, `ix_accounts_user`, `ix_accounts_parent`). Goose `-- +goose Up` and `Down` (`DROP TABLE accounts`).
- Produces sqlc queries (file `accounts.sql`; every one filters `user_id`):
  - `CountActiveAccounts(ctx, userID uuid.UUID) (int64, error)`
  - `InsertAccount(ctx, InsertAccountParams) (Account, error)`; params: `UserID`, `ParentAccountID *uuid.UUID`, `Name`, `Type`, `InstitutionCode *string`, `InstitutionName`, `Currency string`, `IsBudgeted bool`, `Color string`
  - `LockAccountTree(ctx, LockAccountTreeParams{UserID, ID}) ([]Account, error)`: the account and its direct children, `ORDER BY id FOR UPDATE`
  - `ListAccountTree(ctx, ListAccountTreeParams{UserID, ID}) ([]Account, error)`: same rows, no lock, `ORDER BY sort_order, created_at, id`
  - `ListAccounts(ctx, ListAccountsParams{UserID, IncludeArchived bool}) ([]Account, error)`: `ORDER BY sort_order, created_at, id`
  - `UpdateAccount(ctx, UpdateAccountParams) (Account, error)`: params `ID, UserID, Version` (expected), nullable `Name, Color, SortOrder, IsBudgeted`, `SetInstitution bool` with `InstitutionCode, InstitutionName`; sets `version = version + 1, updated_at = now()`; `WHERE id AND user_id AND version`; no row means stale or missing (`pgx.ErrNoRows`)
  - `SyncPocketsInstitution(ctx, SyncPocketsInstitutionParams{UserID, ParentAccountID, InstitutionCode, InstitutionName}) error`
  - `ArchiveAccountTree(ctx, ArchiveAccountTreeParams{UserID, ID}) error`: archives the account and its non-archived children, `version = version + 1`

- [x] **Step 1: Write the failing tests** in `accounts_schema_test.go`, using raw `INSERT`s through a small `insertUser`/`insertAccount` helper (the users CHECKs need `email` and `password_hash`). Assertions use `*pgconn.PgError` code and constraint name:
  - `TestAccountsSchema_PocketMustMatchWallet`: Wallet (IDR, budgeted) then Pocket with currency USD, or `is_budgeted` false, or another user's `user_id` all fail with `23503`; the matching Pocket succeeds.
  - `TestAccountsSchema_WalletFlagCascadesToPockets`: `UPDATE accounts SET is_budgeted = false WHERE id = <wallet>` also flips the Pocket.
  - `TestAccountsSchema_NamesUnique`: same user, same institution, names `Tabungan` and `tabungan` collide (`23505`, `ux_accounts_user_name`); same name at another institution is fine; the same Pocket name under two Wallets is fine, under one Wallet collides (`ux_accounts_pocket_name`); an archived account's name can be reused.
  - `TestAccountsSchema_Checks`: negative `balance_minor`, archived with non-zero balance, malformed `color`, currency `EUR`, type `CARD`, blank name, and `parent_account_id = id` are all rejected.
  - `TestAccountsSchema_DeleteUserWithPockets`: `DELETE FROM users` for a user with a Wallet and two Pockets succeeds and leaves zero `accounts` rows for that user, other users untouched.
- [x] **Step 2: Run** `cd apps/api && go test ./internal/store -run AccountsSchema`. Expected: FAIL (relation "accounts" does not exist).
- [x] **Step 3: Write `00004_accounts.sql`** by copying the accounts block from spec 08.3 (the spec is the source; do not paraphrase), and `accounts.sql` with the queries above (`sqlc.arg`/`sqlc.narg` names chosen so the generated params match the Interfaces block). Run `make -C apps/api generate`.
- [x] **Step 4: Run** the same command plus `go build ./...`. Expected: PASS and clean build.
- [x] **Step 5: Commit** `feat(api): accounts table with pockets and queries (TKT-08)`; add only the five paths above.

---

### Task 2: Contract, routes and the onboarded guard

**Files:**
- Modify: `packages/contract/openapi.yaml`
- Generated: `apps/api/internal/httpapi/api.gen.go`
- Modify: `apps/api/internal/httpapi/authmw.go` (add `onboardedRoutesOf`, `requireOnboarded`)
- Modify: `apps/api/internal/httpapi/router.go` (add the middleware after `requireUser`)
- Create: `apps/api/internal/httpapi/accounts.go` (stub handlers only, replaced in Task 7)
- Test: `apps/api/internal/httpapi/authmw_internal_test.go`

**Interfaces:**
- Produces contract paths (tag `accounts`, `security: [bearerAuth: []]`, `x-requires-onboarded: true` on each, parameter `XClient` is not needed): `listAccounts` GET `/accounts?includeArchived`, `createAccount` POST `/accounts` (201), `getAccount` GET `/accounts/{id}`, `updateAccount` PATCH `/accounts/{id}`, `archiveAccount` POST `/accounts/{id}/archive` (204). Responses 400/401/403/404/409 reference `#/components/responses/Problem`. Schemas: `Money`, `Account`, `AccountList`, `AccountGroup`, `AccountCreate`, `AccountUpdate`, enums `AccountType` (BANK, EWALLET, CASH) and `Currency` (IDR, USD) reusing an existing currency enum if the contract has one. Shapes exactly as the spec 09 accounts block: `Account.pockets` is optional, `parentAccountId` nullable, `institutionCode` nullable.
- Produces: `onboardedRoutesOf(spec *openapi3.T) map[string]bool` (keys `"METHOD /api/v1/path/:param"`, like `bearerRoutesOf`) and `requireOnboarded(auth AuthService) MiddlewareFunc`: for a marked route it calls `auth.Me(ctx, userIDFrom(ctx))`; `!IsOnboarded` aborts with `writeProblem(c, 403, "ONBOARDING_REQUIRED", "finish onboarding first")`; an error from `Me` aborts with 401 `UNAUTHENTICATED`.

- [x] **Step 1: Write the failing tests** in `authmw_internal_test.go`:
  - `TestOnboardedRoutes_FromContract`: `onboardedRoutes()` (wrapper over the embedded spec like `bearerRoutes()`) contains `GET /api/v1/accounts`, `POST /api/v1/accounts`, `GET /api/v1/accounts/:id`, `PATCH /api/v1/accounts/:id`, `POST /api/v1/accounts/:id/archive`, and does not contain `GET /api/v1/auth/me`.
  - `TestOnboardedRoutes_AreRegisteredAndBearer`: every key is a registered gin route and is also in `bearerRoutes()` (a guard without authentication would run with a zero user id).
- [x] **Step 2: Run** `go test ./internal/httpapi -run OnboardedRoutes`. Expected: FAIL (undefined).
- [x] **Step 3: Edit `openapi.yaml`**, then `make -C apps/api generate`, then add stub methods on `*server` for the five operations returning `nil, errors.New("not implemented")` so the strict interface compiles; implement `onboardedRoutesOf` reading `op.Extensions["x-requires-onboarded"]` (the value may arrive as a decoded bool or as `json.RawMessage`; handle both) and the middleware; register it in `NewRouter` after `requireUser` in `Middlewares`.
- [x] **Step 4: Run** `go test ./internal/httpapi` and `cd packages/contract && npm ci --no-fund --no-audit --silent && npm run -s lint`. Expected: PASS (if `npm ci` cannot reach the registry here, say so in the report and leave contract lint to the owner).
- [x] **Step 5: Commit** `feat(api): accounts contract and onboarded route guard (TKT-08)`; add only the files above.

---

### Task 3: Service, create (Wallet and Pocket)

**Files:**
- Create: `apps/api/internal/account/service.go` (types, `NewService`, `Create`, helpers), `apps/api/internal/account/errors.go`
- Test: `apps/api/internal/account/service_test.go` (package `account_test`; helpers `newUser(t, pool, demo bool, base string) uuid.UUID`, `walletInput(name string) account.CreateInput`)

**Interfaces:**
- Produces:
  - `const LimitUser = 40`, `const LimitDemo = 20`, `const DefaultColor = "#1F6FEB"`
  - Errors: `ErrNotFound`, `ErrNameTaken`, `ErrLimitReached`, `ErrVersionConflict`, `ErrAccountNotEmpty`, `ErrArchived`, `ErrCurrencyMismatch` (plain `errors.New`)
  - `type Money struct { AmountMinor int64; Currency string }`
  - `type Account struct { ID uuid.UUID; ParentID *uuid.UUID; Name, Type string; InstitutionCode *string; InstitutionName, Currency string; IsBudgeted bool; Balance Money; Color string; SortOrder int32; IsArchived bool; Version int64; CreatedAt time.Time; Pockets []Account }`
  - `type CreateInput struct { Name string; ParentID *uuid.UUID; Type string; InstitutionCode *string; InstitutionName string; Currency string; IsBudgeted *bool; Color *string }`
  - `func NewService(pool *pgxpool.Pool) *Service`; `func (s *Service) Create(ctx context.Context, userID uuid.UUID, in CreateInput) (Account, error)`
- Validation errors are `*auth.ValidationError`.

- [x] **Step 1: Write the failing tests** (each name states the rule; use `errors.Is` / `errors.As`):
  - `TestCreate_Wallet`: returns an Account with balance 0 in the input currency, version 0, color default, not archived, `ParentID` nil.
  - `TestCreate_TrimsAndValidates`: name `"  Tabungan  "` is stored as `Tabungan`; blank name, 41-rune name, institution name blank or 61 runes, type `CARD`, currency `EUR`, color `red`, missing `IsBudgeted`, over-long institution code each give `ValidationError` with the right field (`name`, `institutionName`, `type`, `currency`, `color`, `isBudgeted`, `institutionCode`) and code (`REQUIRED`, `TOO_LONG`, `INVALID`); a 40-rune Indonesian name with multibyte characters is accepted.
  - `TestCreate_BudgetedNeedsBaseCurrency` (TC-API-011): IDR user, USD budgeted: `ErrCurrencyMismatch`; USD tracking (`IsBudgeted` false) succeeds; USD user can have a budgeted USD account.
  - `TestCreate_NameTaken`: `Tabungan` then ` tabungan ` at the same institution: `ErrNameTaken`; a different institution is fine; after archiving the first (set `is_archived` by SQL with zero balance) the name is free again.
  - `TestCreate_Pocket`: with `ParentID` of a Wallet and only name and color: the Pocket inherits type, institution code and name, currency, `IsBudgeted`, and the Wallet's color when none is given; response `ParentID` is the Wallet.
  - `TestCreate_PocketRules`: parent is a Pocket: `ValidationError` field `parentAccountId` code `NOT_A_WALLET`; parent archived: `ErrArchived`; parent has `balance_minor = 5000` (set by SQL): `ErrAccountNotEmpty`; sending `Type`, `Currency`, `InstitutionName` or `IsBudgeted` together with `ParentID`: `ValidationError` with code `NOT_ALLOWED` on each such field; same Pocket name twice under one Wallet: `ErrNameTaken`, under two Wallets: fine.
  - `TestCreate_ForeignParentIs404`: user B with user A's Wallet id: `ErrNotFound`; nothing inserted.
  - `TestCreate_Limit`: a regular user holds 40 active accounts, the 41st is `ErrLimitReached`; a demo user (`is_demo`, `demo_expires_at` set by SQL) holds 20, the 21st is `ErrLimitReached`; archiving one frees a slot; Pockets count.
  - `TestCreate_ConcurrentAtLimit` (Review Focus 1): demo user with 19, 8 goroutines create at once: exactly one succeeds and the rest return `ErrLimitReached`; `CountActiveAccounts` is 20. Run with `-race`.
- [x] **Step 2: Run** `go test -race ./internal/account`. Expected: FAIL (package missing).
- [x] **Step 3: Implement** `Create`: validate input without the database (collect all field errors, then return one `ValidationError`); then one `platform.WithTx` that calls `LockUserForUpdate`, `GetUserByID` (base currency, `IsDemo`), `CountActiveAccounts` against the limit, and for a Pocket `LockAccountTree(user, parent)` to read and lock the parent (empty result: `ErrNotFound`); insert with `InsertAccount`; map a `23505` on `ux_accounts_user_name` or `ux_accounts_pocket_name` to `ErrNameTaken`. A helper `toAccount(row store.Account) Account` (balance as `Money`) is shared with later tasks.
- [x] **Step 4: Run** the same command. Expected: PASS.
- [x] **Step 5: Commit** `feat(api): account service create with limits and pockets (TKT-08)`.

---

### Task 4: Service, list grouped and detail

**Files:**
- Modify: `apps/api/internal/account/service.go` (or create `list.go` beside it)
- Test: `apps/api/internal/account/list_test.go`

**Interfaces:**
- Consumes: Task 3 types, `toAccount`.
- Produces: `type Group struct { InstitutionCode *string; InstitutionName string; Accounts []Account; Subtotals []Money }`, `type List struct { Groups []Group; Totals []Money }`, `func (s *Service) List(ctx context.Context, userID uuid.UUID, includeArchived bool) (List, error)`, `func (s *Service) Get(ctx context.Context, userID, id uuid.UUID) (Account, error)`.

- [x] **Step 1: Write the failing tests:**
  - `TestList_GroupsByInstitutionCaseInsensitive`: `Bank Jago` and `bank jago` wallets share one group (display name and code of the first Wallet); a second institution forms its own group; group order follows the first Wallet's `sort_order`, then creation order.
  - `TestList_PocketsNestedAndWalletBalanceIsSum`: Wallet with two Pockets whose `balance_minor` are set by SQL to 1000 and 2500: the list shows the Wallet balance 3500, `Pockets` has two entries, and top-level `Accounts` has only the Wallet; the Wallet without Pockets shows its own balance; an archived Pocket is excluded unless `includeArchived`.
  - `TestList_TotalsPerCurrencyWalletsOnly`: IDR Wallet 3500 (with Pockets) plus IDR Wallet 100 plus USD Wallet 700: group subtotals and `Totals` hold one `Money` per currency, sorted by currency code (IDR then USD), and the Pocket amounts are not counted twice.
  - `TestList_OnlyOwnAccounts`: another user's accounts never appear.
  - `TestGet_WalletWithPockets_And_Pocket`: Wallet returns `Pockets`; a Pocket returns `ParentID` and no `Pockets`; archived accounts are still readable by id.
  - `TestGet_ForeignOrUnknownIs404`: `ErrNotFound`.
- [x] **Step 2: Run** `go test -race ./internal/account -run 'List|Get'`. Expected: FAIL.
- [x] **Step 3: Implement** with `ListAccounts` / `ListAccountTree`; grouping, nesting, Wallet balance and totals are plain Go (maps keyed by `lower(institutionName)` and currency; deterministic order as above). Wallet balance = sum of its non-archived Pockets when it has any, else its own `balance_minor`.
- [x] **Step 4: Run** the same command. Expected: PASS.
- [x] **Step 5: Commit** `feat(api): account list grouped by institution and detail (TKT-08)`.

---

### Task 5: Service, update and budgeted toggle

**Files:**
- Modify: `apps/api/internal/account/service.go` (or `update.go`)
- Test: `apps/api/internal/account/update_test.go`

**Interfaces:**
- Consumes: Tasks 3 and 4.
- Produces: `type UpdateInput struct { Version int64; Name, Color *string; InstitutionCode, InstitutionName *string; SortOrder *int32; IsBudgeted *bool }`, `func (s *Service) Update(ctx context.Context, userID, id uuid.UUID, in UpdateInput) (Account, error)` returning the refreshed Account (with Pockets when a Wallet).

Rules: `InstitutionName` set means the institution is replaced (`InstitutionCode` nil then clears the code); `InstitutionCode` without a name is a validation error (`institutionName`, `REQUIRED`). A Pocket may change only name, color and sort order; institution or `IsBudgeted` on a Pocket is `ValidationError` code `NOT_ALLOWED`. An archived account answers `ErrArchived`. A stale version is `ErrVersionConflict`. `IsBudgeted` differing from the current value needs the Wallet and all its Pockets at balance 0 (`ErrAccountNotEmpty`), and `true` needs currency equal to the user's base currency (`ErrCurrencyMismatch`); an unchanged value is a no-op. The toggle reaches Pockets through the foreign key's `ON UPDATE CASCADE`; an institution change goes through `SyncPocketsInstitution` in the same transaction.

- [x] **Step 1: Write the failing tests:**
  - `TestUpdate_NameColorSort`: fields change, `Version` becomes 1, `UpdatedAt` moves, untouched fields stay.
  - `TestUpdate_VersionConflict` (Review Focus 5): old version returns `ErrVersionConflict` and the row is unchanged; two goroutines with the same version: one succeeds, one `ErrVersionConflict`.
  - `TestUpdate_ForeignIs404`: `ErrNotFound`, other user's row unchanged.
  - `TestUpdate_NameTaken`: renaming into an existing active name at the same institution: `ErrNameTaken`.
  - `TestUpdate_ArchivedRejected`: `ErrArchived`.
  - `TestUpdate_InstitutionCascadesToPockets`: changing the Wallet's institution name and code updates both Pockets' copies; clearing the code (name sent, code nil) sets it to NULL on all three rows; `institutionCode` alone is `REQUIRED` on `institutionName`.
  - `TestUpdate_PocketOnlyBasics`: institution or `IsBudgeted` on a Pocket gives `NOT_ALLOWED`; rename works.
  - `TestUpdate_BudgetedToggle`: at zero balance false then true works and the Pockets follow; a Wallet whose Pocket has `balance_minor = 1` gives `ErrAccountNotEmpty` and nothing changes; a USD account for an IDR user cannot become budgeted (`ErrCurrencyMismatch`); sending the current value changes nothing but the version still increments (PATCH always bumps `version`).
- [x] **Step 2: Run** `go test -race ./internal/account -run Update`. Expected: FAIL.
- [x] **Step 3: Implement** in one `WithTx`: `LockAccountTree(user, id)` (empty: `ErrNotFound`), checks in the order archived, version, validation, toggle rules, then `UpdateAccount` (`pgx.ErrNoRows` here means a concurrent change: `ErrVersionConflict`), institution sync, re-read with `ListAccountTree`. Map `23505` to `ErrNameTaken`.
- [x] **Step 4: Run** the same command. Expected: PASS.
- [x] **Step 5: Commit** `feat(api): account update and budgeted toggle (TKT-08)`.

---

### Task 6: Service, archive

**Files:**
- Modify: `apps/api/internal/account/service.go` (or `archive.go`)
- Test: `apps/api/internal/account/archive_test.go`

**Interfaces:**
- Produces: `func (s *Service) Archive(ctx context.Context, userID, id uuid.UUID) error`.

- [x] **Step 1: Write the failing tests:**
  - `TestArchive_ZeroBalance`: Wallet with two zero Pockets: all three archived, versions bumped, `Get` shows `IsArchived`; `List` hides them, `includeArchived` shows them.
  - `TestArchive_NotEmpty`: Wallet with a Pocket at `balance_minor = 100`: `ErrAccountNotEmpty` and none of the three is archived; a Wallet without Pockets at 100: same.
  - `TestArchive_PocketOnly`: archiving one Pocket leaves its Wallet and sibling active.
  - `TestArchive_Twice`: second call `ErrArchived`.
  - `TestArchive_ForeignIs404`: `ErrNotFound`, nothing changed.
  - `TestArchive_WaitsForRowLock` (Review Focus 3): a second transaction holds `SELECT … FOR UPDATE` on the account row and sets `balance_minor = 100` before committing 300 ms later; `Archive` started meanwhile returns only after the commit, with `ErrAccountNotEmpty`; the same flow with the other transaction rolling back archives successfully. Use `pool.Begin` directly for the second transaction.
  - `TestArchive_FreesTheName`: after archive, a new account with the same name and institution can be created.
- [x] **Step 2: Run** `go test -race ./internal/account -run Archive`. Expected: FAIL.
- [x] **Step 3: Implement** in one `WithTx`: `LockAccountTree`, then `ErrNotFound` / `ErrArchived` / `ErrAccountNotEmpty` (any non-archived row in the tree with `balance_minor <> 0`; a TKT-09 follow-up adds the per-cell check), then `ArchiveAccountTree`.
- [x] **Step 4: Run** `go test -race ./internal/account`. Expected: PASS.
- [x] **Step 5: Commit** `feat(api): archive accounts with their pockets (TKT-08)`.

---

### Task 7: HTTP handlers and error mapping

**Files:**
- Modify: `apps/api/internal/httpapi/accounts.go` (replace the Task 2 stubs), `apps/api/internal/httpapi/router.go` (`Deps.Accounts AccountService`), `apps/api/internal/httpapi/errors.go` (map the new errors)
- Test: `apps/api/internal/httpapi/accounts_http_test.go`

**Interfaces:**
- Consumes: `account.Service` methods (Tasks 3 to 6).
- Produces: `type AccountService interface { Create(ctx, uuid.UUID, account.CreateInput) (account.Account, error); List(ctx, uuid.UUID, bool) (account.List, error); Get(ctx, uuid.UUID, uuid.UUID) (account.Account, error); Update(ctx, uuid.UUID, uuid.UUID, account.UpdateInput) (account.Account, error); Archive(ctx, uuid.UUID, uuid.UUID) error }`.
- Error map (status, code): `ErrNotFound` 404 `NOT_FOUND`; `ErrNameTaken` 409 `NAME_TAKEN`; `ErrLimitReached` 409 `LIMIT_REACHED`; `ErrVersionConflict` 409 `VERSION_CONFLICT`; `ErrAccountNotEmpty` 409 `ACCOUNT_NOT_EMPTY`; `ErrArchived` 409 `ARCHIVED`; `ErrCurrencyMismatch` 400 `CURRENCY_MISMATCH`; `*auth.ValidationError` is already mapped.

- [x] **Step 1: Write the failing tests** with an env like `newAuthEnv` plus the account service on the same pool (extend or copy its builder; set `is_onboarded = true, income_frequency = 'DAILY'` by SQL after registering):
  - `TestAccountsHTTP_RequireAuthAndOnboarding` (TC-API-008): without a token each of the five routes answers 401 `UNAUTHENTICATED`; with a token of a user who is not onboarded, 403 `ONBOARDING_REQUIRED`, and the body is `application/problem+json` with `requestId`.
  - `TestAccountsHTTP_CreateGetListUpdateArchive`: the happy path with the spec 09 payloads: 201 body fields (`balance.amountMinor` 0, `version` 0, `parentAccountId` null), list groups and `totals`, PATCH with `version`, then archive 204 and the list is empty.
  - `TestAccountsHTTP_PocketFlow`: create Wallet, create Pocket with `parentAccountId`, list nests it, PATCH on the Pocket with `institutionName` answers 400 `VALIDATION_FAILED` with `errors[].code = NOT_ALLOWED`.
  - `TestAccountsHTTP_ErrorCodes`: 400 `CURRENCY_MISMATCH` (budgeted USD for an IDR user, TC-API-011), 409 `NAME_TAKEN`, 409 `LIMIT_REACHED` (demo user with 20, inserted by SQL), 409 `VERSION_CONFLICT`, 409 `ACCOUNT_NOT_EMPTY`, 409 `ARCHIVED`, 400 `VALIDATION_FAILED` for malformed JSON and a non-UUID id.
  - `TestAccountsHTTP_ForeignIdsAre404` (TC-API-025, Review Focus 2): user B on GET, PATCH, archive and on POST with A's `parentAccountId`: 404 `NOT_FOUND`, and A's account is unchanged afterwards.
- [x] **Step 2: Run** `go test -race ./internal/httpapi -run AccountsHTTP`. Expected: FAIL (stubs return 500).
- [x] **Step 3: Implement** the five handlers: read `userIDFrom(ctx)`, map request DTOs to service inputs and `account.Account` to the generated `Account` (including nested `pockets` and `Money`), keep rules out of the handler. Add `Deps.Accounts` and the error cases.
- [x] **Step 4: Run** `go test -race ./internal/httpapi`. Expected: PASS.
- [x] **Step 5: Commit** `feat(api): accounts endpoints (TKT-08)`.

---

### Task 8: Wiring, docs and full verification

**Files:**
- Modify: `apps/api/cmd/api/main.go` (`Accounts: account.NewService(pool)`)
- Modify: `docs/HANDOFF.md` (status line and a "TKT-08: yang harus kamu jalankan sendiri, dan yang ditunda" section in the style of the TKT-06 one)
- Modify: `docs/superpowers/plans/2026-12-10-tkt-08-accounts.md` (tick the boxes)
- Modify if a task found a gap: the spec part and `docs/SIMPUL-SPEC-v1.0.md`

- [x] **Step 1:** Wire the service in `main.go`; `go build ./...`.
- [x] **Step 2: Run the whole suite and linters available here:** `cd apps/api && go test -race ./... && golangci-lint run ./...`. Expected: PASS. If `golangci-lint` is a different version than CI and reports unrelated findings, list them and fix only those in changed files.
- [x] **Step 3: Check generated code is current:** `make -C apps/api generate && git status --short`. Expected: no diff.
- [x] **Step 4: Write the HANDOFF section.** Must contain: commands the owner runs on the Mac (`make generate` for the Dart client, `make lint test`, `cd apps/mobile && flutter analyze && flutter test` if Task 9 ran); line-by-line review list (migration `00004_accounts.sql` composite FK and indexes, `Create` lock order and limit, `Archive` and `Update` locking, `requireOnboarded`); the deferred table below; the note that no real user can reach these endpoints until TKT-07 sets `is_onboarded`, so the first real exercise is TKT-07.
- [x] **Step 5: Commit** `docs: TKT-08 handoff` and the wiring; do not open a PR (owner asks).

**Deferred, to record in the HANDOFF section**

| Item | Goes to | Why |
| --- | --- | --- |
| Opening balance on create, and its `Idempotency-Key` decision | TKT-10 | needs journals |
| `cells` in account detail; archive and toggle also check every cell | TKT-09 | cells table does not exist |
| Journal history on detail | TKT-13 | needs postings |
| Converted grand total (`totals` is per currency now) | TKT-19 | needs FX rates |
| Institution code checked against the catalog | TKT-07 | catalog does not exist |
| Turning a funded Wallet into one with Pockets (balance moves in one journal) | TKT-10 | needs the ledger; create-Pocket on a funded Wallet answers 409 meanwhile |
| Account period figures on the detail header (ADR-0018 R5) | a ticket after TKT-33 (not scheduled yet) | ADR-0018 is still Proposed |
| Flutter accounts screens (if Task 9 is not run) | with TKT-07 | unreachable before onboarding; no Flutter or Dart here to generate and test |

---

### Task 9 (decision at plan review): plain Flutter accounts screens

Recommended: **skip now, build inside TKT-07.** Reasons: every route answers 403 until TKT-07 sets `is_onboarded`, so no one can see the screens; this container has no Flutter or Dart, so the Dart client cannot be generated and nothing can be analysed or tested here. If you want it anyway, the owner first runs `make generate` and commits the client, then:

**Files:** Create `apps/mobile/lib/features/accounts/data/accounts_repository.dart`, `apps/mobile/lib/features/accounts/presentation/{accounts_screen,account_form_screen,account_detail_screen}.dart` plus controllers; modify `apps/mobile/lib/app/router.dart`, `lib/core/semantics_ids.dart`, `lib/l10n/app_id.arb`, `lib/l10n/app_en.arb` (then `flutter gen-l10n`); tests `apps/mobile/test/accounts_screen_test.dart` and `account_form_test.dart` with `test/support/fake_api.dart`.

- [ ] Tests first: list shows groups with nested Pockets and per-currency totals; create form sends the Wallet payload and shows `NAME_TAKEN` and `LIMIT_REACHED` messages; detail shows balance and Archive with a confirm; Pocket form sends only name, color and parent.
- [ ] Widgets are plain Flutter, UI terms Wallet and Pocket (ADR-0020), identifiers like `accounts.add.button`, `accountForm.name.input`, `accountForm.submit.button`, `accountDetail.archive.button`, and no `kIsWeb`.
- [ ] Verification: `cd apps/mobile && flutter analyze && flutter test` on the owner's machine.

---

## Self-review

- **Spec coverage:** FR-ACC-01 (create; opening balance deferred to TKT-10, stated), 02 (list grouped, totals per currency until TKT-19), 03 (detail; cells and history deferred), 04 (update; type and currency not in the body), 05 and BR-11 (toggle, Task 5), 07 (archive, Task 6), 08 and BR-48 (Pockets, Tasks 1, 3 to 6), BR-41 demo limit (Task 3), TC-API-008 (Tasks 2 and 7), TC-API-011 (Tasks 3 and 7), TC-API-025 (Tasks 3 to 7). INV-9 is a ledger-time rule (TKT-10) and its verification query is already in spec 08.
- **Names:** `LockAccountTree`, `ListAccountTree`, `ListAccounts`, `InsertAccount`, `UpdateAccount`, `SyncPocketsInstitution`, `ArchiveAccountTree`, `CountActiveAccounts` are defined in Task 1 and used with those names in Tasks 3 to 6. `account.Account`, `CreateInput`, `UpdateInput`, `List`, `Group`, `Money` are defined in Tasks 3 to 5 and consumed in Task 7.
- **Open points for the owner's review** (each is a default chosen here, easy to flip): Pockets count toward the 40/20 limit; editing an archived account is refused; the budgeted toggle on a Pocket is refused (it follows its Wallet); `PATCH` always bumps `version`; archived names can be reused.
