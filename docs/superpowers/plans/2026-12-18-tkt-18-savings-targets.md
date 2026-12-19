# TKT-18 Savings targets Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: subagent-driven-development or executing-plans. Steps use checkbox syntax.

**Goal:** Close the savings target feature (BR-29 required contribution; streaks cut, D-66) and prove it.

**Finding:** TKT-14 already ships `requiredPerPeriodMinor` (`internal/budget/period.go`, `envelope/service.go`, `GET /envelopes`, `GET /budget/current`) and the envelope fields `targetMinor`/`targetDate` (TKT-09). The ticket is therefore an audit-and-gap ticket, small (S). Do not rebuild it.

**Branch base:** `tkt-17-reports`. **Spec:** BR-29, BR-26, BR-38 (cut), FR-ENV target rows in `02-requirements.md`, `09` 9.3.

## Global Constraints
Same as the earlier tickets; no new table or endpoint unless a gap below forces it.

## Review Focus
- Target date before today or inside the current period: n is at least 1, never divide by zero.
- Target already reached (`total >= target`): required 0, not negative.
- Money moved in and out during the period does not change the figure (start_total, BR-29).
- Income frequency DAILY and a target date years out: n large, ceil stays exact in int64.
- A reversed posting inside the period is excluded from the net of the period's postings.
- Target on a non-SAVINGS Budget or a target date without a target: 400 (DB CHECKs exist; the API must answer 400, not 500).

## Tasks
### Task 1: Audit against BR-29
- Read the existing implementation and its tests; write a table in the PR description that maps each BR-29 clause to a test name. For every Review Focus line without a test, write the failing test first, then fix.
- [ ] audit table, [ ] missing tests, [ ] fixes, [ ] commit.
### Task 2: Target progress fields
- Only if absent from `Envelope`: `targetProgressPercent` is a client computation, do NOT add. Add nothing to the contract unless the audit finds BR-29 output missing on `GET /envelopes/{id}` (check: single read returns the same `requiredPerPeriodMinor` as the list).
- [ ] test single-read parity, [ ] fix if needed, [ ] commit.
### Task 3: Docs
- Spec 16 TKT-18 row (done; streaks cut), HANDOFF, spec 18 note: the mobile "Target baru" tile and spotlight tour are not built (HANDOFF lists them). `make lint test`, `go test -race ./...`.
