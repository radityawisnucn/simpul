# TKT-16 Bills and recurring Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: subagent-driven-development or executing-plans. Steps use checkbox syntax.

**Goal:** Recurring items (bills and expected income): CRUD, settle, due list, monthly totals, demo limit, and counting them in `/budget/current` (BR-31, BR-46). Creates `recurring_items`, so `journal_entries.recurring_item_id` is finally filled.

**Architecture:** New package `internal/recurring` (service, pure date functions for BR-36, BR-37, BR-34). Settle calls the existing `ledger` income/expense functions inside one tx and advances `next_due_date`. `internal/envelope/current.go` (or `internal/budget`) adds the recurring sums.

**Tech Stack:** as TKT-15. **Branch base:** `tkt-15-allocate-income` (merge PR of TKT-15 first).

**Spec:** FR-REC-01 to 04, `08-data-schema.md` recurring_items, `09-api-contract.md` 9.2, `10` BR-31, BR-34, BR-36, BR-37, BR-41, BR-46, spec 16 TKT-16.

## Global Constraints
Same as TKT-15 (minor units, ledger-only postings, idempotency, user_id filters, contract first, 404 for foreign ids). Limit 50 recurring items per user, demo 25 (BR-41), checked under the user-row `FOR NO KEY UPDATE` lock (BR-48 pattern).

## Review Focus
- Anchor day 31, MONTHLY: 28/29 Feb then 31 Mar, no drift (BR-36); leap year; QUARTERLY and YEARLY clamping (29 Feb anchor).
- Settle twice with the same key: one journal. Settle two different keys concurrently: no double advance (row lock `FOR UPDATE` on the item, ordered after account locks per ADR-0006).
- Settle when the account would go below zero: 409 `INSUFFICIENT_FUNDS`, next due date unchanged.
- Paused item: no reminders, projection, totals; resume moves `next_due_date` to first occurrence >= today (BR-37).
- Delete item with settled journals: journals keep `recurring_item_id` null (ON DELETE SET NULL; guard trigger must allow it, see migration).
- EXPENSE envelope on a tracking account: 400 `ENVELOPE_NOT_ALLOWED`; INCOME with envelope: 400.

## Tasks
### Task 1: Migration 00011 recurring_items
- `apps/api/db/migrations/00011_recurring_items.sql`: table per spec 8.3 (with `category_id`), `ix_recurring_due`; `ALTER journal_entries ADD recurring_item_id uuid REFERENCES recurring_items(id) ON DELETE SET NULL`. `journal_guard` must still allow the cascade `SET NULL` update of that column (only that change, only from the FK action); test it.
- [ ] failing migration test, [ ] migration, [ ] sqlc `recurring.sql`, [ ] generate, [ ] commit.

### Task 2: Pure date and amount functions
- `internal/recurring/schedule.go`: `NextDue(anchor time.Time(date), cycle Cycle, settled int) time.Time` (BR-36), `FirstOnOrAfter(anchor, cycle, today)` (BR-37), `Occurrences(anchor, cycle, settled, until) []date` (for projection, includes overdue), `MonthlyEquivalent(amount int64, cycle Cycle) int64` (BR-34: WEEKLY*52/12, BIWEEKLY*26/12, QUARTERLY/3, YEARLY/12, floor; multiply before divide in int64, guard overflow with the 1 to 999,999,999,999 amount cap).
- Tests first, table-driven, with the spec examples (31 Jan -> 28 Feb -> 31 Mar).
- [ ] tests, [ ] code, [ ] commit.

### Task 3: CRUD endpoints
- `GET /recurring-items` (list with `nextDueDate`, `daysUntilDue`, `monthlyEquivalentMinor` in base currency, and top-level `monthlyTotalMinor` over active items; foreign currency conversion waits for TKT-19: default, record in spec 18, foreign items are listed, excluded from the total, `monthlyTotalApproximated`... no: add `monthlyTotalExcludesForeign: true` when any is excluded), `POST`, `PATCH /{id}` (fields + `isActive` for pause or resume), `DELETE`. Currency follows the account. Category per BR-10 (use Task 2 of TKT-15 validation helper). Limit BR-41 with `LIMIT_REACHED`.
- Tests: validation matrix, 404 foreign id, limit 50 and demo 25, pause and resume.
- [ ] contract + generate, [ ] tests, [ ] code, [ ] commit.

### Task 4: Settle
- `POST /recurring-items/{id}/settle` body `{amountMinor?, occurredAt?}` (defaults to item values and now), `Idempotency-Key` required, 201 `JournalDetail` with `recurringItemId` set. Uses `ledger` income or expense in one tx, sets `last_settled_at`, advances `next_due_date` by exactly one occurrence from the anchor and settled count (store `settled_count` is not in the schema: derive next from the current `next_due_date` using `NextDue` stepping one cycle; keep the anchor for clamping). Paused item: 409 `RECURRING_PAUSED`.
- Tests: expense and income, advance, insufficient funds leaves it unchanged, replay, concurrency (10 goroutines, different keys: exactly the number of distinct advances, no lost update; with `-race`).
- [ ] tests, [ ] contract + generate, [ ] code, [ ] commit.

### Task 5: Count recurring items in /budget/current
- Add `projection.incomeDueMinor` and `billsDueMinor`; `expectedLeftMinor` per BR-31 (budgeted accounts only, due date <= period end, overdue included, weekly counted every occurrence); `safeToSpendPerDayMinor` per BR-46 subtracts overdue or due-by-period-end EXPENSE occurrences. Remove the "without recurring items" notes in spec 9.3.
- Tests: weekly bill in a monthly period counts every occurrence, paused excluded, tracking account excluded, overdue included, pool floor at zero.
- [ ] tests, [ ] contract + generate, [ ] code, [ ] commit.

### Task 6: Docs
- Spec 16 TKT-16 row, `docs/HANDOFF.md`, `docs/spec/18` defaults. Mobile bills UI keeps in-memory data (mobile half not done), 7-day Home card (FR-REC-04) is a client filter on the list, not built here.
- [ ] `make lint test` and `go test -race ./...` green.
