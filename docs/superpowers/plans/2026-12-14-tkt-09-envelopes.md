# TKT-09 Envelopes and Cells Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Every user has Dana Bebas; an onboarded user can create, list, read, update and archive Budgets; accounts report their cells.

**Architecture:** Migration 00005 adds `envelopes` and `account_envelope_balances` and a trigger that gives every new user Free Funds, so no registration path can skip it. A new `internal/envelope` package follows `internal/account`. Nothing here writes a cell: only the ledger will (TKT-10).

**Tech Stack:** Go, pgx, sqlc, goose, oapi-codegen. No new dependency.

**Spec:** `docs/spec/08` 8.3 and 8.4, `docs/spec/09`, FR-ENV-01 to 06, BR-11, BR-12, BR-26, BR-41.

## Global Constraints

- Money is int64 minor units. Every query filters by `user_id`; a foreign id answers 404.
- Contract first: edit `openapi.yaml`, then `make generate`. Never edit generated code.
- Cells are never written outside `internal/ledger`; lock accounts in ascending id order.

## Not in this ticket

`default_category_id` (no categories table yet), spent per period, required contribution (BR-29), history summary (all need the ledger or income periods), reorder (FR-ENV-07, `sortOrder` is patchable), the Flutter screens' connection to the API.

## Review Focus

- Archiving a Budget while the ledger writes a cell: archive locks every account of the user first. TKT-10 must re-read `is_archived` after locking accounts.
- A Budget must not be creatable past the limit by two requests at once.
- Another user's Budget id answers 404 on read, update and archive.
- Free Funds keeps its name, has no limit or target and cannot be archived.
- A user who registered before this migration also has Free Funds.

---

### Task 1: Migration 00005
`apps/api/db/migrations/00005_envelopes.sql`; test `internal/platform/db_test.go` (backfill and trigger).

### Task 2: Envelope service
`apps/api/db/queries/envelopes.sql`, `apps/api/internal/envelope/{service,update,errors}.go` with tests: create, list with totals, get with cells, update, archive, limits.

### Task 3: Account side
`internal/account`: `cells` on detail; archive and budgeted toggle require zero cells.

### Task 4: Contract and HTTP
`packages/contract/openapi.yaml`, `internal/httpapi/envelopes.go`, error mapping, wiring in `cmd/api/main.go`, regenerated Go and Dart code; HTTP tests.

### Task 5: Docs
`docs/spec/08` and `09`, `docs/HANDOFF.md`.
