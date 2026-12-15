# TKT-10 Ledger Core Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Money can enter and leave an account: income, expense, opening balance and the move of a funded Wallet into its first Pocket, all as append-only journals with idempotency.

**Architecture:** Migration 00006 adds `journal_entries`, `postings`, `idempotency_keys` and the append-only triggers. A new `internal/ledger` is the only writer of postings, balances and cells; it exposes `Service.Income/Expense` and two tx-level primitives (`OpenBalance`, `MoveToPocket`) that `account.Create` calls inside its own transaction. A small `internal/idempotency` package wraps a transaction (`Run`) so the key row commits with the journal.

**Tech Stack:** Go, pgx, sqlc, goose, oapi-codegen. No new dependency.

**Spec:** `docs/spec/08` 8.3 and 8.4, `docs/spec/09`, `docs/spec/10` BR-01 to BR-05, BR-12, BR-13, BR-41, ADR-0004, 0006, 0007, 0020; TC-API-012, 013, 014, 023, 024, 038.

## Global Constraints

- Money is int64 minor units. Every query filters by `user_id`; a foreign id answers 404.
- Only `internal/ledger` writes postings, `accounts.balance_minor` and cells, inside `platform.WithTx`, after locking account rows `FOR UPDATE` in ascending id order. Order of locks: idempotency advisory lock, user row (demo only), accounts, then plain reads of the envelope.
- Contract first: edit `openapi.yaml`, then `make generate`. Never edit generated code.
- Journals and postings are append-only; corrections are reversals (TKT-12).

## Decisions taken here (recorded as D-72, owner reviews)

1. `POST /accounts` always requires `Idempotency-Key` (428 without it). Whether it creates a journal depends on the opening balance and on a funded parent, which the client cannot know.
2. Creating the first Pocket under a funded Wallet moves the Wallet's whole balance and every non-zero cell into the new Pocket in one `ACCOUNT_TRANSFER` journal (ADR-0020). An `openingBalanceMinor` on the same request is a second journal on the Pocket.
3. Idempotency requests are serialised per key with `pg_advisory_xact_lock`, taken before every other lock; keys older than 24 h count as absent (BR-13) and the hourly job deletes them.
4. `amountMinor` is 1 to 999,999,999,999 (the opening balance limit of FR-ONB-13, which also stops int64 overflow at the boundary). `occurredAt` is required.
5. Not in this ticket: `categoryId` (no categories table), `recurring_item_id`, journal list and detail (TKT-12, 13), the INV-5 verification query (it would flag history after a budgeted toggle, so the service test is the guard).

## Review Focus

- Two requests with the same key at once: one journal, same response.
- Expense and Pocket creation on the same Wallet at once: either order ends consistent, never a posting on a Wallet that has Pockets.
- Budget archived while an expense on it is in flight: the ledger re-reads `is_archived` after locking.
- An expense that would take the account below zero changes nothing.
- A demo user at 500 journals cannot add one more, including through an opening balance.
- Deleting a user or purging a demo that has journals works; a direct UPDATE or DELETE on postings fails.

---

### Task 1: Schema, triggers, queries

**Files:** Create `apps/api/db/migrations/00006_ledger.sql`, `apps/api/db/queries/ledger.sql`, `idempotency.sql`, `reconcile.sql`; test `apps/api/internal/store/ledger_schema_test.go`.

- [ ] Write tests first: UPDATE and DELETE on `postings` raise; UPDATE of `journal_entries.type` or `occurred_at` raises, of `note` passes; DELETE passes only after `SELECT set_config('simpul.allow_purge','on',true)` (TC-API-023). Run, see them fail.
- [ ] Migration per spec 8.3 without `category_id`, `recurring_item_id` and the category CHECK; guards copied from 8.3. Down drops tables then functions.
- [ ] Queries: `LockAccountsByID` (`id = ANY`, `ORDER BY id FOR UPDATE`), `AccountHasChildren`, `GetFreeFundsID`, `InsertJournal`, `InsertPosting`, `AddAccountBalance` (guarded by `balance_minor + delta >= 0`, no row means insufficient), `AddCellBalance` (upsert, returns balance), `ListNonZeroCells`, `CountJournals`; idempotency lock/get/put/delete-expired; one reconcile query per INV-1, 2a, 2b, 4, 8, 9 returning offending ids as text.
- [ ] `make generate`; run the schema tests, expect pass. Commit.

### Task 2: Idempotency package

**Files:** Create `apps/api/internal/idempotency/idempotency.go`, `idempotency_test.go`.

**Produces:** `type Key struct{ ID uuid.UUID; Hash string }` (nil ID = no key), `ErrReused`, `Hash(method, path string, body any) (string, error)`, `Run[T any](ctx, pool, userID, key Key, fn func(*store.Queries) (T, error)) (T, error)`, `Purge(ctx, pool) (int64, error)`.

- [ ] Tests: replay returns the stored value and does not call fn; same key other hash gives `ErrReused`; fn error stores nothing; two goroutines with one key call fn once; a key row older than 24 h is ignored and overwritten; `Purge` deletes only expired rows.
- [ ] Implement: advisory lock on `userID:key`, get, compare, fn, put (status 201, JSON body). Commit.

### Task 3: Ledger service (income, expense, reconcile)

**Files:** Create `apps/api/internal/ledger/{errors.go,ledger.go,reconcile.go}` and tests.

**Produces:** `NewService(pool, clock)`, `(*Service).Income/Expense(ctx, userID uuid.UUID, key idempotency.Key, in EntryInput) (Result, error)`, `Reconcile(ctx, q) (map[string][]string, error)`; errors `ErrNotFound, ErrArchived, ErrInsufficientFunds, ErrEnvelopeNotAllowed, ErrAccountHasPockets, ErrLimitReached`.

- [ ] Tests (each fails first): income on budgeted account lands in Free Funds cell; expense with envelope; expense above account balance is `ErrInsufficientFunds` and leaves nothing (TC-API-012); cell below zero gives warning `CELL_OVERSPENT` (TC-API-013); envelope on tracking account `ErrEnvelopeNotAllowed` (TC-API-014); archived account and archived envelope `ErrArchived`; foreign account or envelope `ErrNotFound`; Wallet with a Pocket `ErrAccountHasPockets`; occurredAt outside now-5y..now+5min, amount 0 or above 999,999,999,999, note over 140 are validation errors; demo user at 500 journals `ErrLimitReached`; Reconcile is empty after a seeded run of 200 random income and expense (fixed seed); 50 goroutines of expenses on one account never go below zero and reconcile clean; two same-key calls make one journal.
- [ ] Implement per the lock order above. Commit.

### Task 4: Opening balance and Wallet-to-Pocket move

**Files:** Modify `apps/api/internal/account/service.go` (and its tests), create `apps/api/internal/ledger/open.go`.

**Produces:** `ledger.OpenBalance(ctx, q, userID, demo bool, acct store.Account, amount int64, at time.Time) (int64, error)`, `ledger.MoveToPocket(ctx, q, userID, demo bool, wallet, pocket store.Account, at time.Time) (int64, error)` (return the Pocket's new balance). `CreateInput` gains `OpeningBalanceMinor int64` and `Key idempotency.Key`.

- [ ] Tests: opening balance on budgeted Wallet makes an `OPENING_BALANCE` journal and a Free Funds cell; on a tracking account no cell; negative or above cap is `openingBalanceMinor` INVALID; funded budgeted Wallet with cells (Free Funds negative, Food positive) gets a Pocket: Wallet ends at zero with zero cells, Pocket holds the same cells, one journal that sums to zero, `Reconcile` empty; funded tracking Wallet likewise; balance zero but cells non-zero also moves; second Pocket needs no journal; replay with the same key returns the first account.
- [ ] Remove the balance and cell refusal from `lockParent` (the INV-9 guard now moves the money). Update the TKT-08 and TKT-09 tests that expected `ACCOUNT_NOT_EMPTY` on a funded parent. Commit.

### Task 5: Contract and HTTP

**Files:** Modify `packages/contract/openapi.yaml`; create `apps/api/internal/httpapi/journals.go`, `idempotency.go`; modify `accounts.go`, `errors.go`, `router.go`, `cmd/api/main.go`; tests `journals_http_test.go`, update `accounts_http_test.go`.

- [ ] Contract: `IdempotencyKey` header parameter (optional in the schema so the server answers 428 itself), `POST /journals/income` and `/journals/expense`, `openingBalanceMinor` on `AccountCreate`, 422 and 428 responses. `make generate` (Go and Dart).
- [ ] Tests: missing key 428, malformed key 400 field `Idempotency-Key`, replay 201 identical, other body 422 `IDEMPOTENCY_KEY_REUSED`, expense 201 with `warnings`, every error code of Task 3 at its HTTP status, not onboarded 403, foreign account 404.
- [ ] Handlers and error mapping, new code `ACCOUNT_HAS_POCKETS` (409). Commit.

### Task 6: Purge, jobs, deletion

**Files:** Modify `internal/demo/purge_test.go`, `internal/auth/delete_test.go`, `internal/platform/every.go` (+test), `cmd/api/main.go`.

- [ ] Tests: demo purge removes a demo user that has journals, postings and keys (TC-API-038); `DeleteAccount` of a user with journals works; a panic in a job is logged and the next run still happens.
- [ ] Hourly `idempotency-purge` job beside `demo-purge`; `Every` recovers and logs the error reason (the deferred item in HANDOFF "job kedua"). Commit.

### Task 7: Docs and verification

**Files:** `docs/spec/{02,08,09,10,14,16,18}`, `docs/SIMPUL-SPEC-v1.0.md` (regenerate), `docs/HANDOFF.md`, `CLAUDE.md` status line.

- [ ] D-72; FR-ACC-08, BR-48, 9.2 table, 9.3 payloads, 9.4 `ACCOUNT_HAS_POCKETS`, TKT-10 row, handoff section "TKT-10". Run `make lint test`. Self-review the diff against Review Focus with `3-code-audit:mp-code-review`.
