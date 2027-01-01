<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 17. AI Agent Operating Rules

### 17.1 Loop for every ticket

1. Read the ticket, its FR, BR, TC ids and the relevant parts of this pack.
2. Write or update the OpenAPI entries first; regenerate.
3. Write failing tests (TDD) for the business rules touched.
4. Implement the smallest change that passes; keep handlers thin.
5. Run lint, format, all tests; check coverage.
6. Add semantics identifiers and ID/EN strings for UI.
7. Self-review against Definition of Done; then a fresh-context review.
8. The owner reviews ledger, locking, idempotency, migrations and budget math line by line before merge.

### 17.2 CLAUDE.md template (repository root)

```markdown
# Simpul

Personal finance tracker: accounts x envelopes (cell model), double-entry journal, budget periods,
wealth, bills, member cards. Go API + Flutter (Android APK, PWA). Spec: docs/spec/.

## Commands
- api: cd apps/api && make lint test run
- generate: make generate   (oapi-codegen, sqlc, dart client)
- mobile: cd apps/mobile && flutter analyze && flutter test && flutter run
- web: flutter build web --release

## Hard rules
- Money is int64 minor units. Never float64 for money, prices, quantities or rates (use decimal).
- Only internal/ledger writes postings and balances, inside platform.WithTx, after locking
  account rows in ascending id order with SELECT ... FOR UPDATE.
- Every journal-creating endpoint requires Idempotency-Key; write the idempotency row in the same tx.
- Journals and postings are append-only. Corrections are reversals or amendments.
- Every query filters by user_id. Foreign ids return 404.
- Contract first: edit packages/contract/openapi.yaml, then regenerate. Never edit generated code.
- Every interactive widget has Semantics(identifier: SemanticsIds.x) using screen.element.kind.
- No hard-coded UI strings; add keys to app_id.arb and app_en.arb.
- UI terms equal code terms: account = Wallet (a child account = Pocket), envelope = Budget, Free Funds = Dana Bebas (ADR-0020).
- Bank card art only as listed in `SOURCES.md` (ADR-0021); no other bank logos. Marks of services on bills only as listed in `brand_marks.dart` (ADR-0052).

## Workflow
- Branch tkt-XX-name, Conventional Commits, PR template with TKT/FR/TC ids.
- TDD for business rules. Update docs/spec in the same PR when behaviour changes.

## Do not
- Add an ORM, a second backend service, or a new dependency without an ADR.
- Check kIsWeb in UI code; use PlatformCapabilities.
- Log emails, tokens, OTPs, card numbers or passwords.
```

### 17.3 Prompt hygiene

One ticket per session; paste the ticket and the relevant spec parts, not the whole pack; ask for tests first; reject changes outside the ticket's scope; record any new decision as an ADR before coding it.

### 17.4 Parallel branches (keep merges conflict-free)

- Merge a branch with `make sync-main`: it merges `origin/main`, takes `main`'s generated files and regenerates them (`make generate`, `make spec`, and `flutter gen-l10n` for `l10n/gen`), and stops only on hand-written conflicts.
- Files that tickets only add to side by side are merged by `scripts/merge_disjoint.py` from inside `make sync-main`: `app_*.arb` keys, `semantics_ids.dart` ids and the ticket rows of spec 16. Both sides' changes are kept (yours first); a file where both sides changed the same line, or an existing ARB key, stays conflicted for a person. `make lint` tests the helper.
- Run `make sync-main` before the first push of a PR and again as soon as another PR merges first. A PR that turns "conflicting" after a sibling merged is fixed by `make sync-main` and a push, not by hand-editing markers.
- Merge sibling PRs one at a time, oldest first, and let the rest sync after each. Open a branch from `main`, not from a sibling, unless it needs the sibling's code; then say so in the PR and merge the base first.
- In spec 16 change only the row of your own ticket, and add new ARB keys and ids as whole lines without reformatting their neighbours.
- Do not edit the generated files by hand, and do not rewrite shared status lines (the HANDOFF header) in a ticket branch.
- Wire a new service in `cmd/api/main.go` with one `deps.X = ...` assignment per line, in alphabetical order.
- Decision ids and migration numbers are first come first served: before the first commit of a branch, read `origin/main` and the open PRs (`gh pr list`) for the highest `D-n` and `000NN_` in use and take the next free ones; record them in the PR description. If another branch lands first, renumber in the later branch. `make lint` runs `scripts/check-numbers.sh`, which fails on a duplicate `D-n` or migration number (the union merge of spec 18 would otherwise keep both silently).
