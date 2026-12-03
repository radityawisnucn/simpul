# ADR-0007: Idempotency keys stored in the same transaction

Date: 2026-12-03. Status: Accepted.

## Context
Mobile networks drop responses; users double-tap. A retried write must never record money twice.

## Decision
Every endpoint that creates a journal or completes onboarding requires an `Idempotency-Key` UUID. The table `idempotency_keys (user_id, key)` stores the SHA-256 of method, path and canonical body plus the response. The row is inserted in the same transaction as the journal. Same key + same hash replays the stored response; same key + different hash returns 422 IDEMPOTENCY_KEY_REUSED. Keys expire after 24 hours (hourly cleanup job). The app generates the key when the user opens a form and reuses it for retries of that submission.

## Consequences
A crash can never leave a journal without its key or the reverse. Clients must keep the key across retries.

## Alternatives
In-memory cache (rejected: lost on restart); unique constraint on business fields (rejected: legitimate duplicates exist, two coffees of the same price).
