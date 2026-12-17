# Simpul

Personal finance tracker: accounts × envelopes (cell model), double-entry journal, budget periods,
wealth, bills & recurring, member cards. Go API + Flutter (Android APK, PWA for iOS/desktop).

Status: **TKT-01 to TKT-06 and TKT-08 merged to main.** PR #10 (docs, ADR-0021) is open; PR #12 (ADR-0018/0019 Accepted) merged 2026-12-15 and PR #4 was closed without merge the same day. PR #13 (TKT-09 envelopes), #14 (TKT-10 ledger), #15 (TKT-11 transfers) and #16 (mobile UI and language switch) are open. ADR-0018, 0019, 0020 and 0021 are Accepted (onboarding unblocked). TKT-07 (backend and the mobile connection to the API) is done on branch `tkt-07-connect-api` (stacked on #16, no PR yet). UI Tagihan, Kekayaan, Kartu member dan tur produk ada di branch `claude/figcraft-dark-light-prototype-9ceb7a` (lihat HANDOFF). Next: open its PR after #13 to #16 merge, then TKT-13 and TKT-14 (history and period figures). Hosting is deferred to TKT-02D (D-54). Start each new session by reading `docs/HANDOFF.md`.
UI follows the FigCraft mockups (ADR-0022, D-74): tokens from `docs/design/colors/`, shared widgets in `lib/core/design/`. Features drawn there but absent from the spec need an ADR first.

## Where things are
- Spec (source of truth): `docs/spec/` — start at `docs/spec/README.md`. Single-file copy for reading: `docs/SIMPUL-SPEC-v1.0.md` (generated, do not edit)..
- Decisions: `docs/adr/` (one ADR per significant decision; new decision = new ADR before code).
- Tickets, milestones, cut list: `docs/spec/16-delivery-plan-tickets-risks.md`.
- Business rules and formulas: `docs/spec/10-business-rules-and-calculations.md`.
- Schema DDL and invariants: `docs/spec/08-data-schema.md`.
- API contract: `docs/spec/09-api-contract.md` (becomes `packages/contract/openapi.yaml` in TKT-01).

## Commands (from TKT-01 on)
- db: `make dev-db` (PostgreSQL 16 on localhost:5433; 5432 is taken by a native Postgres on the owner's Mac); copy `.env.example` to `.env`
- api: `cd apps/api && make lint test run`
- generate: `make generate` (oapi-codegen, sqlc, dart client)
- mobile: `cd apps/mobile && flutter analyze && flutter test && flutter run`
- web: `flutter build web --release`, serve `build/web` on port 5050 (APP_ORIGIN; macOS AirPlay owns 5000)
- stack: `make stack-up` / `make stack-down` (api image + Postgres from `infra/docker-compose.yml`, api on 127.0.0.1:18080; set POSTGRES_PASSWORD and JWT_SECRET in `infra/.env`); `make infra-test` smoke-tests the image
- all: `make lint test` from the root

## Hard rules
- Money is int64 minor units (IDR exponent 0, USD 2). Never float64 for money, prices, quantities or rates; use decimal.
- Only `internal/ledger` writes postings and balances, inside `platform.WithTx`, after locking
  account rows in ascending id order with `SELECT ... FOR UPDATE`. Cells are never locked separately.
- Every journal-creating endpoint requires `Idempotency-Key`; write the idempotency row in the same tx.
- Journals and postings are append-only. Corrections are reversals (keep the original occurred_at) or amendments.
- Every query filters by user_id. Foreign ids return 404.
- Contract first: edit `packages/contract/openapi.yaml`, then regenerate. Never edit generated code.
- Every interactive widget has `Semantics(identifier: SemanticsIds.x)` using `screen.element.kind`.
- No hard-coded UI strings; add keys to `app_id.arb` and `app_en.arb`.
- UI terms equal code terms: account = Wallet (a child account = Pocket), envelope = Budget, Free Funds = Dana Bebas (ADR-0020).
- Bank card art only as listed in `apps/mobile/assets/cards/SOURCES.md` (ADR-0021, owner's risk; repo stays private while committed). No other bank logos; institutions without art use colored monograms.
- Staging never holds real user data.

## Workflow
- Branch `tkt-XX-name`, Conventional Commits, PR template with TKT/FR/TC ids. main → staging, tag → production.
- TDD for business rules. Update `docs/spec` in the same PR when behaviour changes.
- Owner reviews ledger, locking, idempotency, migrations and budget math line by line before merge.

## Skills (mandatory when writing code)
Call these through the Skill tool at the start of the matching work; do not skip them because a task looks small.

| When | Skills |
| --- | --- |
| Every ticket, before code | `2-coding:writing-plans` (plan from the TKT + spec parts) |
| Implementing a plan | `2-coding:executing-plans`, or `2-coding:subagent-driven-development` when tasks are independent |
| Any business rule, feature or bugfix | `2-coding:test-driven-development` (tests first) |
| Any bug, failing test or unexpected behaviour | `2-coding:systematic-debugging` before proposing a fix |
| All code | `2-coding:ponytail` (smallest change that fully solves the ticket) |
| Go code | `golang-testing`, `golang-concurrency` (ledger, locks, jobs), `golang-database` (pgx, sqlc, transactions), `golang-continuous-integration` (workflows) |
| Flutter code | `flutter-apply-architecture-best-practices`, `flutter-setup-declarative-routing` (go_router), `flutter-add-integration-test` |
| UI and design system | `2-ui-design:ui-ux-pro-max` + `antislop` + `antislop-ui` (+ `antislop-layoutmobile`, `antislop-human`) |
| Cloning a web reference 1:1 or extracting a design.md | `antislop-pixel` (Playwright installed; output into a scratch folder, never straight into `apps/`) |
| New decision or docs drift | `documentation-and-adrs` |
| Ticket finished, review | `3-code-audit:mp-code-review` + `antislop-code` |

`humanizer` and `caveman` stay off for code and code comments.

## Do not
- Add an ORM, a second backend service, or a new dependency without an ADR.
- Check `kIsWeb` in UI code; use `PlatformCapabilities`.
- Log emails, tokens, OTPs, card numbers or passwords.
- Use a self-hosted GitHub runner (public repo).
