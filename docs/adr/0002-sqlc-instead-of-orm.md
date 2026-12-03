# ADR-0002: pgx + sqlc instead of an ORM

Date: 2026-12-03. Status: Accepted.

## Context
The ledger depends on explicit row locks, lock ordering, window functions and constraint errors. ORMs such as GORM hide the SQL that matters most and make lock order hard to review.

## Decision
Use pgx/v5 as the driver and sqlc to generate type-safe Go from plain SQL files in `apps/api/db/queries`. Migrations are goose SQL files in `apps/api/db/migrations`, applied at startup. Decimals map to shopspring/decimal.

## Consequences
- Every `SELECT ... FOR UPDATE` is visible in a `.sql` file and in review.
- CI fails if generated sqlc code differs from the committed code.
- Dynamic filters (journal list) need careful SQL with nullable parameters instead of a query builder.

## Alternatives
GORM (rejected: hides locking); hand-written database/sql (rejected: boilerplate, no type safety); Ent (rejected: heavier, schema-in-code).
