# ADR-0006: Pessimistic account-row locks in ascending id order

Date: 2026-12-03. Status: Accepted.

## Context
Concurrent writes (double taps, two devices, transfers in opposite directions) must not lose updates, break INV-1 to INV-3, or deadlock.

## Decision
Every money operation runs in one READ COMMITTED transaction that first locks all involved `accounts` rows with `SELECT ... FOR UPDATE ORDER BY id`. Cells are protected by their account's lock and never locked separately. A caller that also needs its own row (a recurring item, TKT-16) takes it after the account locks: idempotency key, demo user row, accounts ascending, then that row. Metadata edits (names, colors, limits) use an optimistic `version` column instead.

## Consequences
- Deadlock-free by construction; one rule to review.
- A concurrency test (100 goroutines doing crossed transfers) and a property test (1,000 random operations, zero reconciliation drift) are mandatory in CI.

## Alternatives
SERIALIZABLE isolation with retries (rejected: retry logic everywhere, harder to explain); optimistic versioning on balances (rejected: retries on hot accounts).
