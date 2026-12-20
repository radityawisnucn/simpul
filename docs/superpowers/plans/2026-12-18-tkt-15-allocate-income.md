# TKT-15 Allocate income Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: subagent-driven-development or executing-plans. Steps use checkbox syntax.

**Goal:** Allocate Free Funds of one account to Budgets (`POST /allocations`), with Repeat last and Fill shortfalls, and create the `categories` table so `category_id` is finally filled.

**Architecture:** `ledger.Allocate` already writes ALLOCATION journals (used by onboarding). Wrap it in an HTTP endpoint with the usual `Idempotency-Key`, add two read endpoints, enable amend of ALLOCATION (BR-07), and add migration 00008 for categories. Order: categories first (TKT-16 and TKT-17 need them), then allocations.

**Tech Stack:** Go (Gin, oapi-codegen, pgx, sqlc, goose), PostgreSQL 16, Flutter client regenerated only.

**Spec:** `docs/spec/02-requirements.md` (FR-TRF-08), `08-data-schema.md` (categories, journal_entries), `09-api-contract.md` (9.2 allocations, 9.3), `10-business-rules-and-calculations.md` BR-04, BR-07, BR-09, BR-10, BR-29. Depends on TKT-14 (merged).

## Global Constraints
- Money is int64 minor units. Only `internal/ledger` writes postings, inside `platform.WithTx`, account rows locked in ascending id order `FOR UPDATE`; cells never locked alone.
- Every journal-creating endpoint needs `Idempotency-Key`, row written in the same tx. Every query filters by `user_id`; foreign ids are 404.
- Contract first (`packages/contract/openapi.yaml`, then `make generate`). Never edit generated code.
- New decision = ADR or entry in `docs/spec/18`. Update `docs/spec` in the same PR.

## Review Focus
- Allocation total above Free Funds of that account's cell: 409 `INSUFFICIENT_FUNDS`, nothing written.
- Same Budget twice, Free Funds as a line, archived Budget, tracking account, Wallet with Pockets: field errors, not 500.
- Two concurrent allocations on one account never overdraw Free Funds (race test).
- Repeat last on an account with no allocation: empty list, not 404. Last allocation voided: skipped.
- Category of the wrong type for the journal (BR-10): 400.

## Tasks
### Task 1: Migration 00008 categories
- Create `apps/api/db/migrations/00008_categories.sql`: `categories` table per spec 8.3 seeded with the 13 EXPENSE and 7 INCOME codes (spec 8.7 line "Categories"); `ALTER TABLE envelopes ADD default_category_id uuid REFERENCES categories(id)` (EXPENSE category only, enforced in service); `ALTER TABLE journal_entries ADD category_id uuid REFERENCES categories(id)` plus `CHECK (category_id IS NULL OR type IN ('INCOME','EXPENSE','REVERSAL'))`; replace `journal_guard` so an UPDATE may change `note`, a first `reversed_at`, and `category_id` (BR-09).
- Test (migration test in `internal/testdb` style used by 00007): guard still rejects amount or type updates, allows category change; seed counts 13 and 7.
- [ ] failing test, [ ] migration, [ ] sqlc queries `ListCategories`, `GetCategory` in `db/queries/categories.sql`, [ ] `make generate`, [ ] commit.

### Task 2: Fill category_id where it was left null
- Contract: `categoryId` (nullable uuid) on `POST /journals/income`, `POST /journals/expense`, `JournalDetail`, `PATCH /journals/{id}` (with `note`), `defaultCategoryId` on Envelope create/update/response; `categories` array (`id`, `code`, `type`, `icon`) in `GET /onboarding/catalog`.
- Behaviour: BR-10. EXPENSE uses EXPENSE categories, INCOME uses INCOME; default for EXPENSE is the Budget's `default_category_id`; wrong type is 400 `VALIDATION_FAILED` field `categoryId` `WRONG_TYPE`, unknown id `UNKNOWN`. Reversal copies the original's category; amend carries the original's category unless the request sets one.
- Tests (TDD): table-driven service tests per rule; HTTP tests for each endpoint; `internal/ledger` test that reversal and amend copy the category.
- [ ] tests, [ ] contract, [ ] generate, [ ] code, [ ] `make lint test`, [ ] commit.

### Task 3: POST /allocations
- Contract: `POST /allocations` body `{accountId, occurredAt?, lines[{envelopeId, amountMinor}]}` (spec 9.3), 201 `JournalDetail`. Errors per spec 9.4 (`ENVELOPE_REQUIRED`, `INSUFFICIENT_FUNDS`, `ACCOUNT_HAS_POCKETS`, `ARCHIVED`, 404).
- Handler in `internal/httpapi/allocations.go` calling a new `ledger.AllocateJournal(ctx, userID, AllocateInput) (Journal, error)` that opens `platform.WithTx`, locks the account (and user row for demo), calls the existing `Allocate`, and returns the journal. 1 to 30 lines.
- Enable amend of ALLOCATION: remove the `NOT_REVERSIBLE` branch in `internal/ledger` amend for ALLOCATION; an amend body is the same shape as `POST /allocations`.
- Tests: success (postings: one negative Free Funds, N positive), insufficient, duplicates, idempotent replay, key reuse 422, concurrency (20 goroutines, `-race`) never lets Free Funds go below zero, void restores cells, amend of ALLOCATION.
- [ ] tests first, [ ] contract + generate, [ ] code, [ ] green, [ ] commit.

### Task 4: GET /allocations/last and /allocations/shortfalls
- `GET /allocations/last?accountId=`: lines of the newest non-reversed ALLOCATION on that account (amend chain: newest), `{journalId, occurredAt, lines[]}`, or `{lines: []}`.
- `GET /allocations/shortfalls?accountId=` (FR-TRF-08): per active Budget, `suggestedMinor = max(remaining - held, 0)` for Budgets with a limit (`remaining` = limit - spent in the BR-23 to 25 window, `held` = that Budget's cell on this account; as built, see D-85), or `requiredPerPeriodMinor` (BR-29, not netted) for SAVINGS with target date; reduce nothing, cap nothing: the client compares with Free Funds. Default (record in spec 18): a Budget already at or above its figure is omitted; overspent cells are not covered.
- Reuse `internal/budget` and `envelope.Current`; no new period math.
- Tests: last with amend chain and void; shortfalls with limit, over limit, SAVINGS target, none.
- [ ] tests, [ ] contract + generate, [ ] code, [ ] commit.

### Task 5: Docs and wrap-up
- Spec 8.3 and 9.2 text, spec 16 TKT-15 row ("done on branch, mobile half not done"), `docs/HANDOFF.md`, defaults in `docs/spec/18`. Mobile: the Free Funds card and Allocate screen are not built here (mobile half, as TKT-14).
- [ ] `make lint test` and `cd apps/api && go test -race ./...` green.
