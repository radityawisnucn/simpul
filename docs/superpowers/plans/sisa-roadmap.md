# Remaining roadmap to beta (written 2026-12-22)

Goal: everything left in the delivery plan (spec 16) up to **beta to friends** (M6). Out of scope here: TKT-26 to TKT-30 (marketing site, README and video, QA phase, public release), which come after beta.

## 1. Status check (2026-12-22, `main` at `6ff0ec6`)

`gh pr list --state all` and `gh issue list` show **no open PR and no open issue**. The "in progress" items in the request are already merged:

| Item | PR | State |
| --- | --- | --- |
| TKT-17 mobile (ratio card, six month trend, foreign count) | #50 | merged |
| TKT-31 demo sample data (`POST /onboarding/sample`) | #51 | merged |
| TKT-33 CSV export, backend and mobile | #52, #53 | merged |
| TKT-22 PWA polish, partial (manifest, phone frame, update prompt) | #54 | merged |
| MVP five screens, corrections, manage Wallet and Budget | #48, #49 | merged |
| TKT-14, 15, 16, 18, 19 mobile | #42 to #47 | merged |
| Backend TKT-09 to TKT-24 | #13 to #41 | merged (TKT-23 cut, D-66) |

**Merge list: nothing to merge.** The first PR of the next step is the docs-only PR for this plan (branch `docs-sisa-roadmap`).

Still open, from `docs/HANDOFF.md` and spec 16:

| Open item | Needs |
| --- | --- |
| Edit a transaction's date, account or Budget | mobile only: `POST /journals/{id}/amend` already takes `accountId`, `envelopeId`, `occurredAt` (and the transfer ids) |
| Pocket on its own: rename, adjust balance, archive | mobile only: `PATCH /accounts/{id}`, `/adjust`, `/archive` take a Pocket id |
| Budget kind, period, target date | mobile only: `PATCH /envelopes/{id}` has `kind`, `budgetPeriod`, `targetDate` |
| Activity rows for ALLOCATION, ADJUSTMENT, OPENING_BALANCE, FX_TRANSFER, corrections; load more | mobile only |
| Record screen: Budget with no money selectable, category chip (FR-TXN, TKT-15); Home period label | mobile only (category source must be checked, see W2-B) |
| Bills: edit amount, cycle, date; "mark received" opens Allocate; BR-41 limit of 50; savings target edit and delete | mobile only |
| TKT-32 quick text entry (BR-47) | mobile only, first on the cut list |
| Net worth and IDR/USD toggle on Home and Wallet tab | mobile only if the contract allows, else stop |
| 429 message (TKT-24 mobile half), refresh on app resume, FR-ONB-16 demo sheet check | mobile only |
| Reports and foreign conversion per journal date (BR-35, `displayCurrency`, `approximated`) | backend, no migration |
| Unreachable in-memory sample paths (`sampleDataProvider`, Wealth, Bills, Cards, Wallet) | mobile cleanup |
| ADR-0024 QR, ADR-0025 PWA offline copy, D-54 hosting, logo | owner decision (section 4) |
| TKT-02D deploy pipeline, TKT-25 release pipeline, TKT-22 icons and iOS Safari pass | blocked by section 4 |

No wave needs a migration (00012 is the last, and every item above uses existing tables). The "one migration per wave" cap is therefore not hit; if a subagent finds it needs one, it stops and reports.

## 2. Rules every subagent brief carries

- Model sonnet, effort high. Own git worktree and branch `tkt-XX-name`, cut from the latest `main` (or from the named dependency branch, named in the PR description). Never `docs/design/references/` or `.claude/`.
- Skills: `ponytail:ponytail` (smallest change, reuse widgets and tokens) and `superpowers:test-driven-development` for the main flow. Report to the coordinator in caveman style: result, files, problems.
- Done means: `cd apps/mobile && flutter analyze && flutter test` pass. Backend also: `make lint test` and `go test -race`, and regenerate sqlc and the Dart client if OpenAPI changed.
- CLAUDE.md hard rules apply: every interactive widget has `Semantics(identifier: SemanticsIds.x)`; no hard-coded UI strings (keys in `app_id.arb` and `app_en.arb`); UI terms equal code terms (Wallet, Pocket, Budget, Dana Bebas); no new dependency; never edit generated code; money is int64 minor units.
- Stop and report, do not guess, when the ticket needs a product decision, a new endpoint, or a contract change beyond spec 09.
- Commit in small logical Conventional Commits ending with the `Co-Authored-By` line. Do not push and do not open a PR; the coordinator does that after the wave review. Do not wait for CI.
- Parallel mobile branches all add keys to the same `.arb` files. Run `make sync-main` before the first push and after a sibling PR merges; it merges side-by-side additions and regenerates l10n.
- Update `docs/spec` in the same branch when behaviour changes, and the matching spec 16 row. Do not touch `docs/HANDOFF.md` (the coordinator does at wave end).

## 3. Waves

Each wave: at most 3 parallel branches, no shared files between them. After the wave: one `mp-code-review` pass over all branches, fixes by the same subagents, PRs (not draft), merge order list to the owner, then the owner merges and the leftover branches rebase onto `main`.

### Wave 1: edit what already exists (mobile, no migration)

Status: built and reviewed; PRs #55 (W1-A), #56 (W1-B), #57 (W1-C) wait for the owner to merge. Ticket ids TKT-35 to TKT-37 were assigned at dispatch; branches are `tkt-35-edit-journal-fields`, `tkt-36-pocket-manage`, `tkt-37-budget-kind-period`. Lesson for later briefs: allow `features/record/presentation/journal_attempt.dart` (shared error texts) in every brief that adds a server error code.

| ID | Ticket | Done when | Files | Depends |
| --- | --- | --- | --- | --- |
| W1-A | `tkt-35-edit-journal-fields`: change date, Wallet/Pocket and Budget of an INCOME or EXPENSE, and the accounts and Budgets of a transfer, from the journal detail | form pre-filled from the journal, sends `POST /journals/{id}/amend` with the full corrected journal, one `Idempotency-Key` per attempt, errors (`NOT_ALLOWED`, `ALREADY_REVERSED`, `INSUFFICIENT_FUNDS`, `VERSION_CONFLICT`) have messages, widget tests per type | `features/activity/presentation/journal_detail_screen.dart`, a new `features/activity/presentation/journal_edit_*.dart`, the amend call in `features/money/data/` | none |
| W1-B | `tkt-36-pocket-manage`: rename, adjust balance and archive a Pocket from the Wallet detail | Pocket rows open a detail or sheet with the same confirm dialog (`core/design/confirm_dialog.dart`) as Wallet; `ACCOUNT_NOT_EMPTY`, `NAME_TAKEN`, `VERSION_CONFLICT` messages; tests | `features/wallet/presentation/wallet_detail_screen.dart` and new files beside it | none |
| W1-C | `tkt-37-budget-kind-period`: change kind (Needs, Wants, Savings), period and target date of a Budget | edit form in the Budget detail menu; kind away from SAVINGS removes the target (server rule, shown in the copy); `PATCH /envelopes/{id}` with fresh `version`; tests | `features/budgets/presentation/budget_detail_screen.dart`, `target_form*.dart`, new form file | none |

### Wave 2: completeness of lists and forms (mobile)

| ID | Ticket | Done when | Files | Depends |
| --- | --- | --- | --- | --- |
| W2-A | `tkt-38-activity-rows`: Activity and Wallet history show ALLOCATION, ADJUSTMENT, OPENING_BALANCE, FX_TRANSFER and reversal/amend rows; "load more" on Activity | the running balance no longer jumps between two visible rows; tests with a fixture of every journal type | `features/activity/`, `features/money_view/activity_record.dart` | W1-A merged (same screen family) |
| W2-B | `tkt-39-record-gaps`: Budgets with no money selectable on the record screen (BR-03 allows it); category chip prefilled from the Budget if a category source exists; period label on Home's Terpakai/Masuk | the three behaviours with tests; if no endpoint lists categories (`GET /onboarding/catalog` is the only source), do the first and third, report the second | `features/record/presentation/record_screen.dart`, `features/money_view/envelopes.dart`, `features/home/presentation/home_screen.dart` | none |
| W2-C | `tkt-40-bills-targets`: edit amount, cycle and date of a Bill; "mark received" opens Allocate; BR-41 limit of 50 shown as a message; edit and delete a savings target | `PATCH`/`DELETE /recurring-items/{id}` and `PATCH /envelopes/{id}` wired; confirm dialog from the shared helper (replace the copied delete dialogs in Bills, Wealth, Cards when touched); tests | `features/bills/`, `features/allocate/` (entry point only), `features/budgets/presentation/target_form_screen.dart` | W1-C merged |

### Wave 3: quick entry, Home figures, hardening (mobile)

| ID | Ticket | Done when | Files | Depends |
| --- | --- | --- | --- | --- |
| W3-A | `tkt-32-quick-entry`: BR-47 parser (amount `25k`, `25rb`, `1,5jt`, `25.000`; account; Budget; today/yesterday/kemarin) and the quick line on Add | pure Dart parser with table tests first; fills the form, saves nothing; unmatched words go to the note. First to cut if the schedule slips | `features/record/domain/quick_entry*.dart` (new), record screen entry point | W2-B merged |
| W3-B | `tkt-41-home-networth`: net worth on Home from `GET /wealth/summary`, IDR/USD toggle on Home and Wallet tab, rate date label | works with `FX_UNAVAILABLE`; if the toggle needs a server parameter the contract lacks, build net worth only and report | `features/home/`, `features/wallet/presentation/wallet_screen.dart`, a new provider (not `money_view_provider.dart`) | none |
| W3-C | `tkt-42-mobile-hardening`: 429 "too many attempts" message with `Retry-After`; refresh money data on app resume; check FR-ONB-16 (a demo sheet before a demo starts; today only a hint line) and build it if missing | tests per behaviour; `money_view_provider.dart` is only edited here | `core/api_error.dart`, `features/auth/`, `features/setup/presentation/demo_start_screen.dart`, `features/money_view/money_view_provider.dart` | none |

### Wave 4: backend conversion and cleanup

| ID | Ticket | Done when | Files | Depends |
| --- | --- | --- | --- | --- |
| W4-A | `tkt-43-report-fx`: foreign-currency journals converted at the journal date's rate in `GET /reports/summary` and `/cashflow` (BR-35); `displayCurrency` accepted; `approximated` and `excludedJournalCount` set honestly | tests per BR-35 case (exact date, nearest earlier, none), `-race`, reconciliation unchanged, no migration; stop if the 9.3 payload must change | `apps/api/internal/report/`, `internal/fx/` (read side), `db/queries/reports.sql`, spec 09 and 10 | none |
| W4-B | `tkt-44-sample-cleanup`: delete the in-memory sample paths no screen reaches (`sampleDataProvider`, in-memory Wealth, Bills, Cards, Wallet repositories) | behaviour identical, tests that only exercised dead paths removed, fewer lines | `features/*/data/sample_*`, `features/*/data/in_memory_*`, provider wiring | W3 merged (provider files overlap) |
| W4-C | `tkt-45-report-fx-mobile`: Reports screen and the foreign note use the converted figures and the `approximated` label | Dart client regenerated from W4-A; tests | `features/report/` | W4-A merged |

W4-C starts after W4-A is merged; W4-A and W4-B run together.

### Wave 5: release (blocked, see section 4)

Not started until the owner answers. Planned shape, so the answers can be sized:

| ID | Ticket | Unlocked by |
| --- | --- | --- |
| W5-A | `tkt-46-qr-cards`: QR encoder, QR in the card form, reference fixtures | ADR-0024 |
| W5-B | `tkt-47-pwa-card-cache`: encrypted IndexedDB cache for cards | ADR-0025 |
| W5-C | TKT-22 rest: app icons (PWA 192, 512, maskable, Android launcher, apple-touch 180), splash logo | logo file |
| W5-D | TKT-02D: compose projects staging and prod, pull-based deployer with health-check rollback, GHCR push, Pages deploys, STAGING banner, backup job and restore drill, runbooks | D-54 |
| W5-E | TKT-25: signed APK on tag, SHA-256, install guide, beta invitation text; needs the release keystore and the 02D pipeline | D-54, keystore, W5-C |

## 4. Needs your decision (put last on purpose)

1. **ADR-0024, QR on member cards.** A) add the pure-Dart `qr` package, pinned, with fixtures and one manual scan on a phone. B) write the encoder in the repo (about 300 lines, no package). C) drop QR from FR-CRD-01 and the API enum. **Recommend A.**
2. **ADR-0025, offline card copy on the PWA** (Android is already built on the Keystore). A) IndexedDB with AES-GCM and a non-extractable key (about 100 lines, needs a real-browser test, and iOS Safari is the risky part). B) store it readable and say so in the privacy text. C) no offline cards on the PWA. **Recommend A, and fall back to C for the beta if the iOS test fails.**
3. **D-54, hosting.** A) a small VPS you pay for. B) the friend's homelab (ADR-0009's default; no access exists yet). Compose, deployer and backup stay host-agnostic, so the choice can change later. **Recommend A.** Either way I need from you: the domain bought (`simpul.my.id` or the nearest), a Cloudflare account with Pages and an R2 bucket, the Resend sender, the Google OAuth clients (web and Android SHA-1), and a release keystore generated by you and stored as CI secrets, never in the repo.
4. **Logo.** The handoff says do not invent one. A) send a square SVG or PNG (at least 1024 px) and W5-C builds every icon from it. B) ship the beta with the default Flutter icons. **Recommend A.**
5. **Scope calls** (answer "ya" to take my defaults): keep TKT-32 quick entry in wave 3 but cut it first if the schedule slips; skip ADR-0018 R5 (period figures in the account detail header, never scheduled); skip the iOS Safari pass until you can lend a device or simulator session.

## 5. Beta gate (checked by the coordinator before tagging, not by subagents)

All waves merged; `make lint test` green on `main`; staging deployed and smoke-tested; restore drill done once; signed APK installs next to the staging flavor; owner walks the five core flows on a real Android phone and the PWA on an iPhone (brightness channel, Keystore copy, share sheet, update prompt are untested on devices today).
