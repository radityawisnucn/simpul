# Connect the Mobile App to the Backend Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use subagent-driven-development (recommended) or executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A user can finish the setup wizard against the real API and then see their Wallets, Pockets and Budgets on Home, record income and expenses, and transfer, all stored by the ledger.

**Architecture:** Phase A adds the missing TKT-07 backend: catalog, `PATCH /me`, an atomic `POST /onboarding/complete` built from the existing in-transaction helpers (`account.CreateTx`, `envelope.CreateTx`, `ledger.Allocate`). Phase B adds a repository layer over the generated Dart client (`simpul_api`) and swaps the in-memory `moneyViewProvider` for server data, keeping the in-memory path for demo sample data (a demo user is never onboarded on the server until TKT-31).

**Tech Stack:** Go (Gin, oapi-codegen, pgx, sqlc, goose), Flutter (Riverpod 3, go_router, dio via `simpul_api`, gen-l10n).

**Spec:** `docs/spec/02-requirements.md` (FR-ONB-01, 04 to 14, NFR-I18N-01), `docs/spec/09-api-contract.md` (catalog, `PATCH /me`, `POST /onboarding/complete`), `docs/adr/0018-account-first-setup-and-product-tour.md` (budget types), `docs/adr/0020-*` (Wallet, Pocket, Budget), `docs/spec/10-business-rules-and-calculations.md` (BR-02, BR-03, BR-04, BR-41, BR-48), `docs/spec/16-delivery-plan-tickets-risks.md` (TKT-07).

Branch: `tkt-07-connect-api`, from `tkt-14-sync` (= PR #16 branch, which contains TKT-09 to TKT-11). Its PR targets `tkt-14-home-ui` until #13 to #16 merge, then `main`.

## Global Constraints

- Money is int64 minor units; never float. Amounts 1 to 999,999,999,999 (`ledger.MaxAmountMinor`), opening balance 0 to the same cap (FR-ONB-13); 1 to 40 accounts (Pockets count), 0 to 30 Budgets; demo users 20 accounts, 15 Budgets (BR-41).
- Only `internal/ledger` writes postings, balances and cells, inside one transaction, locking account rows in ascending id order before reading Budgets. Lock order: idempotency key, user row, accounts, plain reads. Cells are never locked separately.
- `POST /onboarding/complete` requires `Idempotency-Key` (428 without; the all-zero UUID is 400 `VALIDATION_FAILED` on `Idempotency-Key`; a stored key is answered before the body is validated; same key + other body is 422 `IDEMPOTENCY_KEY_REUSED`). All or nothing. A second call after success is 409 `ONBOARDING_ALREADY_COMPLETED` and changes nothing.
- Every query filters by `user_id`; foreign ids are 404. Contract first: edit `packages/contract/openapi.yaml`, run `make generate`, never hand-edit generated code (including `packages/api_client_dart` and `docs/SIMPUL-SPEC-v1.0.md`, which is regenerated with the command in its header).
- Every interactive widget has `Semantics(identifier: SemanticsIds.x)` named `screen.element.kind`; no hard-coded UI strings (keys in `app_id.arb` and `app_en.arb`); UI terms: account = Wallet, child = Pocket, envelope = Budget, Free Funds = Dana Bebas; no `kIsWeb` in UI code; no logging of emails, tokens, OTPs, card numbers or passwords; no new dependency without an ADR (so no `uuid` package: write the 6-line UUIDv4).
- TDD for every business rule; Conventional Commits; docs in English except `docs/HANDOFF.md` (Indonesian); update `docs/spec` in the same PR; commit trailer `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`.

## Decisions taken here (record as D-75, "owner, pending")

1. The Flutter institution list stays local (it carries the card art and colours); the backend catalog (`apps/api/internal/catalog/catalog.json`) is the source for validation, and a Flutter test fails when the two code lists differ.
2. The wizard draft maps to `POST /onboarding/complete` like this. Same-named Budgets of different Pockets become one envelope (ADR-0018 R1, case-insensitive) with one allocation per Pocket.
   - Limit: kind `NEEDS` (Budgets flagged `wants` by the "Fun" preset: `WANTS`), `budgetPeriod` from the income frequency (`daily` DAILY, `weekly` and `biweekly` WEEKLY, `monthly` MONTHLY), `budgetLimitMinor` = the sum of the amounts entered for that Budget; allocation per leaf = the amount entered on it.
   - Bill: kind `NEEDS` without a limit; allocation = the amount. The due day is **not stored** until TKT-16 creates `recurring_items`; `recurringItems` stays `[]`.
   - Saving: kind `SAVINGS`, `targetMinor` = the sum of the amounts entered for that Budget, no target date; allocation per leaf = the amount entered on it.
3. An allocation larger than the Pocket's Free Funds cell is 409 `INSUFFICIENT_FUNDS` and nothing is saved (the wizard already prevents it, ADR-0018 R2).
4. A demo user who picks "sample data" keeps the in-memory sample (no server calls); a demo user who picks "start empty" runs the wizard and completes like anyone else.
6. The wizard does not send `timezone` (the app has no IANA source without a new dependency, which needs an ADR); the server default `Asia/Jakarta` stays. `profile.locale` is the active app language (FR-ONB-02 has no wizard language step in the mockups).
7. The amount keypad keeps treating typed digits as minor units for IDR. For USD the keypad has no decimal key, so "5" is $0.05; USD entry is left as it is in this plan and raised to the owner (FR-TXN-12 does not define it).
8. Money and Budget identity in mobile state uses server ids, not names (`BudgetView.id`); the case-insensitive same-name merge happens only in the wizard draft and in `buildCompleteRequest`.
5. Until TKT-13 (history) and TKT-14 (budget engine) exist, Home's spent and income figures, Activity and the "last three" list show only what was recorded in this session (display only); they are not read from the server.

## Review Focus

1. `complete` retried with the same key replays the first 201; a new key after success is 409 `ONBOARDING_ALREADY_COMPLETED`; both change nothing.
2. A failure midway (41st account, duplicate Wallet name, over-allocation, unknown institution) leaves no accounts, no journals, `is_onboarded` still false.
3. Bad references: a `parentRef` that is unknown or points at a Pocket, a duplicate `clientRef`, an allocation to a Wallet that has Pockets, an allocation `envelopeRef` that does not exist → 400 `VALIDATION_FAILED` with the field, nothing saved.
4. The mobile client reuses one `Idempotency-Key` per confirm attempt, so a token refresh or a retry after a timeout cannot create twice.
5. Home with a server error or an empty account list shows a retry state and the last good data; it never crashes.
6. A demo user in sample mode never calls a domain endpoint (the server would answer 403 `ONBOARDING_REQUIRED`).

---

## Phase A: backend (TKT-07)

### Task 1: Catalog and the institution check

**Files:**
- Create: `apps/api/internal/catalog/catalog.go`, `apps/api/internal/catalog/catalog.json`, `apps/api/internal/catalog/catalog_test.go`, `apps/api/internal/httpapi/onboarding.go`
- Modify: `packages/contract/openapi.yaml` (`GET /onboarding/catalog`, schema `Catalog`), `apps/api/internal/account/service.go` (`validateCreate`), `apps/api/internal/httpapi/router.go` (`Deps.Catalog`), `apps/api/cmd/*/main.go` wiring
- Test: `apps/api/internal/httpapi/onboarding_http_test.go`, account service test

**Interfaces:**
- Produces:
  ```go
  type Institution struct { Code, Name, Type, Currency string; Budgeted bool }   // Type BANK | EWALLET | CASH
  func Institutions() []Institution          // from the embedded JSON, order as in the file
  func Known(code string) bool
  ```
  `GET /onboarding/catalog` (auth, not onboarded-guarded) → `{institutions[], currencies: ["IDR","USD"]}`; JSON codes equal the Flutter list in `apps/mobile/lib/features/setup/domain/institutions.dart` (same codes, names, types, currency, budgeted flag).

- [ ] **Step 1: Failing tests:** `TestKnown` (`jago` true, `nope` false, every JSON code lower-case `[a-z0-9]+`, no duplicates); HTTP `TestCatalogHTTP` (401 without a token, 200 for a not-yet-onboarded user with `institutions` non-empty containing `jago` budgeted=true and `bybit`... only codes present in the Flutter list); account service `TestCreate_RejectsUnknownInstitutionCode` (400 `VALIDATION_FAILED`, field `institutionCode`, code `UNKNOWN`); a Pocket (inherits) and a nil code are unaffected.
- [ ] **Step 2: Run** `cd apps/api && go test ./internal/catalog ./internal/httpapi ./internal/account -run 'Known|Catalog|UnknownInstitution'` → FAIL.
- [ ] **Step 3: Implement** the package (`//go:embed catalog.json`), the contract entry, `make generate`, the handler, the check in `validateCreate` (only when `InstitutionCode != nil`).
- [ ] **Step 4: Run** `go test ./... && golangci-lint run` → PASS.
- [ ] **Step 5: Commit** `feat(api): onboarding catalog and the institution check (TKT-07)`.

### Task 2: `PATCH /me`

**Files:** Modify `packages/contract/openapi.yaml` (`PATCH /me`, schema `MeUpdate`), `apps/api/internal/auth/profile.go` or a new `apps/api/internal/auth/update_profile.go`, `apps/api/db/queries/users.sql` (`UpdateUserProfile`), `apps/api/internal/httpapi/auth.go` (or `me.go`), tests next to them.

**Interfaces:**
- Produces: `func (s *Service) UpdateProfile(ctx context.Context, userID uuid.UUID, in ProfileUpdate) (Profile, error)` with `ProfileUpdate{DisplayName *string; Locale *string; Timezone *string; IncomeFrequency *string; IncomeAnchor *time.Time}`; `PATCH /me` returns the `Me` body of `GET /auth/me`. Only the fields present change. `baseCurrency` is not patchable here (set by `complete`).

- [ ] **Step 1: Failing tests:** locale `en` persists and `GET /auth/me` shows it; `fr` → 400 field `locale`; timezone `Asia/Jakarta` ok, `Mars/Base` → 400 field `timezone`; `incomeFrequency` DAILY clears the anchor, WEEKLY/BIWEEKLY/MONTHLY without an anchor → 400 field `incomeAnchor`; empty body → 200 unchanged; display name trimmed, 1 to 60 runes (same as register); works for a demo user and before onboarding; 401 without a token.
- [ ] **Step 2: Run** the focused tests → FAIL.
- [ ] **Step 3: Implement** (contract, `make generate`, sqlc query, service, handler).
- [ ] **Step 4: Run** `go test ./... && golangci-lint run` → PASS.
- [ ] **Step 5: Commit** `feat(api): PATCH /me for profile fields (TKT-07)`.

### Task 3: `ledger.Allocate` (in-transaction helper)

**Files:** Create `apps/api/internal/ledger/allocate.go`; test `apps/api/internal/ledger/allocate_test.go`.

**Interfaces:**
- Produces:
  ```go
  type AllocationLine struct { EnvelopeID uuid.UUID; AmountMinor int64 }
  // Allocate posts one ALLOCATION journal on a leaf account the caller already owns or has locked:
  // one negative Free Funds posting and one positive posting per line (BR-04). The account balance
  // does not change. Returns ErrInsufficientFunds when the Free Funds cell would go below zero,
  // ErrEnvelopeNotAllowed on a tracking account, ErrAccountHasPockets on a Wallet with active Pockets.
  func Allocate(ctx context.Context, q *store.Queries, userID uuid.UUID, demo bool, a store.Account, lines []AllocationLine, at time.Time) error
  ```

- [ ] **Step 1: Failing tests** (`ledger_test` package, helpers from `ledger_test.go`): income 1,000,000 then `Allocate` Food 300,000 and Savings 200,000 → Free Funds cell 500,000, Food 300,000, Savings 200,000, balance 1,000,000, one journal of type `ALLOCATION` with three postings summing to 0, `wantClean`; allocating 1,000,001 → `ErrInsufficientFunds`, nothing written; a line with an archived envelope → `ErrArchived`; a tracking account → `ErrEnvelopeNotAllowed`; an empty `lines` is a no-op (no journal); demo user over 500 journals → `ErrLimitReached`.
- [ ] **Step 2: Run** `go test ./internal/ledger -run Allocate` → FAIL.
- [ ] **Step 3: Implement** with the existing `insertJournal`, `post`, `envelopeFor`; cell check via the posted Free Funds balance returned by `post`.
- [ ] **Step 4: Run** `go test -race ./internal/ledger && golangci-lint run` → PASS.
- [ ] **Step 5: Commit** `feat(api): ledger.Allocate for allocation journals (TKT-07)`.

### Task 4: `POST /onboarding/complete`

**Files:**
- Create: `apps/api/internal/onboarding/service.go`, `apps/api/internal/onboarding/service_test.go`
- Modify: `apps/api/internal/account/service.go` (export `CreateTx`), `apps/api/internal/envelope/service.go` (export `CreateTx`), `packages/contract/openapi.yaml` (`POST /onboarding/complete`, schemas `OnboardingComplete`, `OnboardingResult`), `apps/api/internal/httpapi/onboarding.go`, `router.go`, `errors.go` (`ONBOARDING_ALREADY_COMPLETED` 409), `authmw.go` route set (the endpoint is **not** `x-requires-onboarded`), tests in `onboarding_http_test.go`

**Interfaces:**
- Consumes: `account.CreateTx(ctx, q, userID, in CreateInput) (Account, error)` and `envelope.CreateTx(ctx, q, userID, in CreateInput) (Envelope, error)` (the bodies of today's `create`, unchanged), `ledger.Allocate`, `idempotency.Run`, `catalog.Known`.
- Produces: `func (s *Service) Complete(ctx context.Context, userID uuid.UUID, key idempotency.Key, in Input) (Result, error)`; request body as spec 09 (profile, accounts with `clientRef`/`parentRef`, envelopes with `clientRef`, allocations `{accountRef, envelopeRef, amountMinor}`, `assets: []`, `recurringItems: []`); 201 `{isOnboarded: true, accounts: [{clientRef, id}], envelopes: [{clientRef, id}]}`.

Order inside `idempotency.Run`: validate the request shape (refs, caps, `assets` and `recurringItems` empty) → lock the user row → 409 if already onboarded → update the profile → create Wallets, then Pockets (a Pocket takes its opening balance itself) → create envelopes → one `ledger.Allocate` per allocation account → set `is_onboarded`.

- [ ] **Step 1: Failing tests** (service and HTTP): the spec 09 example body completes: accounts, opening-balance journals, envelopes, an ALLOCATION journal, `GET /auth/me` has `isOnboarded` true, `GET /accounts` lists the Wallet with its Pockets, `GET /envelopes` shows the Budgets, `ledger.Reconcile` clean; replay with the same key → same 201 and no new journal; a new key → 409 `ONBOARDING_ALREADY_COMPLETED`; each Review Focus 2 and 3 case → the right 4xx and **zero** accounts/envelopes/journals and `is_onboarded` false; a tracking Wallet (`isBudgeted: false`) with an allocation → 400; 41 accounts → 409 `LIMIT_REACHED`; a demo user completes and is capped at 20 accounts; 401 without a token; a body with `recurringItems` non-empty → 400 field `recurringItems`.
- [ ] **Step 2: Run** `go test ./internal/onboarding ./internal/httpapi -run Onboarding` → FAIL.
- [ ] **Step 3: Implement** the service and handler; add `CreateTx` exports (rename only, keep the public `Create`); contract + `make generate`.
- [ ] **Step 4: Run** `cd apps/api && go test -race ./... && golangci-lint run` → PASS.
- [ ] **Step 5: Commit** `feat(api): atomic POST /onboarding/complete (TKT-07)`.

### Task 5: Spec and handoff sync for Phase A

**Files:** Modify `docs/spec/09-api-contract.md` (a "TKT-07 builds" paragraph for catalog, `PATCH /me`, complete; error rows), `docs/spec/16-delivery-plan-tickets-risks.md` (TKT-07 row: the Flutter wiring is Phase B of this branch), `docs/spec/18-decision-log-assumptions-backlog.md` (D-75 with the five decisions above, "owner, pending"), `docs/HANDOFF.md` (Indonesian, section "TKT-07 backend: yang perlu kamu review"), `CLAUDE.md` status line; regenerate `docs/SIMPUL-SPEC-v1.0.md`.

- [ ] **Step 1: Edit the docs** as listed (text must match the code: field names, error codes, order of operations).
- [ ] **Step 2: Run** `make lint test` from the repo root → PASS.
- [ ] **Step 3: Commit** `docs: TKT-07 backend spec sync and D-75`.

## Phase B: mobile

### Task 6: Repository layer over the generated client

**Files:**
- Create: `apps/mobile/lib/core/idempotency_key.dart`, `apps/mobile/lib/features/money/data/money_repository.dart` (interface + `ApiMoneyRepository`), `apps/mobile/lib/features/money/data/money_mapper.dart`, `apps/mobile/lib/features/setup/data/onboarding_repository.dart`
- Test: `apps/mobile/test/money/money_mapper_test.dart`, `apps/mobile/test/money/money_repository_test.dart`, `apps/mobile/test/setup/onboarding_request_test.dart`, `apps/mobile/test/idempotency_key_test.dart`
- Modify: `apps/mobile/test/support/fake_api.dart` only if a helper is missing

**Interfaces:**
- Produces:
  ```dart
  String newIdempotencyKey();                         // UUIDv4 from Random.secure(); matches ^[0-9a-f]{8}-...-4...-[89ab]...$
  abstract interface class MoneyRepository {
    Future<MoneyView> load();                         // GET /accounts + GET /envelopes → MoneyView
    Future<JournalOutcome> income({required String accountId, required int amountMinor, required String idempotencyKey, String? note});
    Future<JournalOutcome> expense({required String accountId, String? budgetId, required int amountMinor, required String idempotencyKey, String? note});
    Future<JournalOutcome> transferBudgets({...}); Future<JournalOutcome> transferAccounts({...});
  }
  class JournalOutcome { final bool overspent; }       // warnings contains CELL_OVERSPENT
  abstract interface class OnboardingRepository {
    Future<void> complete(SetupDraft draft, {required String locale, required String idempotencyKey});
  }
  OnboardingComplete buildCompleteRequest(SetupDraft draft, {required String locale}); // pure, the mapping of decision 2
  ```
  Money screens depend only on `MoneyRepository`; errors surface as `ApiError` (existing `core/api_error.dart`).

- [ ] **Step 1: Failing tests:** the key matches the UUIDv4 pattern and two calls differ; `buildCompleteRequest` for a draft with one Wallet (two Pockets), a Limit "Makan" on both Pockets (one envelope, two allocations, limit = sum of the amounts, period MONTHLY), a Bill with `dueDay: 5` (envelope without limit, `recurringItems == []`), a Saving, and a tracking Wallet (no allocations) matches the expected JSON exactly (opening balance on Pockets, 0 on the Wallet); `ApiMoneyRepository.load` over `FakeAdapter` maps a Wallet with a Pocket and cells into `WalletView`/`PocketView`/`BudgetView` (Free Funds cell → `freeFundsMinor`, Budget total across Wallets BR-26) and an empty list → an empty `MoneyView`; `expense` sends the `Idempotency-Key` header and body and returns `overspent: true` for a `CELL_OVERSPENT` warning.
- [ ] **Step 2: Run** `cd apps/mobile && flutter test test/money test/setup/onboarding_request_test.dart test/idempotency_key_test.dart` → FAIL.
- [ ] **Step 3: Implement** the interfaces over `simpulApiProvider` (`AccountsApi`, `EnvelopesApi`, `JournalsApi`, `TransfersApi`, `OnboardingApi` after `make generate`); register `moneyRepositoryProvider` and `onboardingRepositoryProvider`.
- [ ] **Step 4: Run** `flutter analyze && flutter test` → PASS.
- [ ] **Step 5: Commit** `feat(mobile): repositories over the generated API client (TKT-07)`.

### Task 7: The wizard completes against the API

**Files:** Modify `apps/mobile/lib/features/setup/presentation/review_screen.dart`, `done_screen.dart`, `setup_controller.dart` (holds the attempt key), `apps/mobile/lib/features/auth/presentation/session_controller.dart` (refresh `me` after success), `apps/mobile/lib/l10n/app_{id,en}.arb`, `apps/mobile/lib/core/semantics_ids.dart`; Test: `apps/mobile/test/setup/review_submit_test.dart`.

**Interfaces:** Consumes `OnboardingRepository.complete`, `newIdempotencyKey`. The confirm button creates the key once per draft revision (kept in `SetupController`; a new key only after the draft changes), shows a progress state, disables itself while sending, and maps `ApiError` codes (`ONBOARDING_ALREADY_COMPLETED` → treat as done and refresh `me`; `LIMIT_REACHED`, `INSUFFICIENT_FUNDS`, `VALIDATION_FAILED`, network error) to ARB messages with a retry. On success: `sessionController.reloadMe()` → `isOnboarded` true → the router sends the user to `/home`.

- [ ] **Step 1: Failing widget tests** (fake repository): confirm sends once per tap while pending; failure shows the message and keeps the same key on retry; a second tap after a changed draft uses a new key; 409 `ONBOARDING_ALREADY_COMPLETED` ends on the done screen; success lands on `/home` (router redirect from `auth_redirect.dart`).
- [ ] **Step 2: Run** `flutter test test/setup/review_submit_test.dart` → FAIL.
- [ ] **Step 3: Implement.** Keys for new strings in both ARB files; `Semantics` ids `setupReview.confirm.button` (exists) and `setupReview.retry.button`.
- [ ] **Step 4: Run** `flutter analyze && flutter test` → PASS.
- [ ] **Step 5: Commit** `feat(mobile): the setup wizard completes through the API (TKT-07)`.

### Task 8: Home, Wallet and Budgets read the server

**Files:** Modify `apps/mobile/lib/features/money_view/money_view_provider.dart`, `apps/mobile/lib/app/tab_shell.dart` (loading and error state), `apps/mobile/lib/l10n/app_{id,en}.arb`; Test: `apps/mobile/test/money_view/server_money_view_test.dart`.

**Interfaces:** `moneyViewProvider` stays a synchronous `Provider<MoneyView>` so no screen changes: sample mode (demo + sample data) → the existing in-memory view; otherwise → the last good result of `serverMoneyProvider` (`FutureProvider<MoneyView>` calling `MoneyRepository.load`, refreshed by `ref.invalidate` after any post), falling back to `MoneyView.empty`. The tab shell shows a loading indicator on the first load and a retry banner on error (`moneyLoadProvider` exposes the `AsyncValue`).

- [ ] **Step 1: Failing tests:** non-sample user: Home shows the server's Wallet and Free Funds; Budgets are grouped and routed by `id` (two Budgets whose names differ only in case stay two rows only if the server returned two ids; `/budgets/<id>` opens the right one, no user text in the route or in a Semantics id); first load shows the indicator; a failing load shows the retry banner and a retry reloads; empty accounts → the empty Home, no crash; a demo user with sample data never calls the repository (fake records zero calls).
- [ ] **Step 2: Run** the test → FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter analyze && flutter test` → PASS.
- [ ] **Step 5: Commit** `feat(mobile): Home and Wallet screens read the server (TKT-07)`.

### Task 9: Catat and Transfer post to the API

**Files:** Modify `apps/mobile/lib/features/record/presentation/record_screen.dart`, `transfer_screen.dart`, `apps/mobile/lib/features/money_view/money_view_provider.dart` (session activity, display only), ARB files; Test: `apps/mobile/test/record/record_api_test.dart`, `apps/mobile/test/record/transfer_api_test.dart`.

**Interfaces:** Consumes `MoneyRepository.income/expense/transferBudgets/transferAccounts`, `newIdempotencyKey`. One key per screen attempt (kept until success or the amount/accounts change). On success: `ref.invalidate(serverMoneyProvider)`, append a display-only record to `sessionActivityProvider` (decision 5) that holds structure (kind, account id, Budget id, amount, currency, time) and no localized text, so a language switch relabels it (audit finding: `Entry.title` and `detail` hold `l10n` text today), show the overspent notice when `JournalOutcome.overspent`. Errors map `INSUFFICIENT_FUNDS`, `ARCHIVED`, `ACCOUNT_HAS_POCKETS`, `SAME_SOURCE_AND_TARGET`, `CURRENCY_MISMATCH`, `VALIDATION_FAILED` and network errors to ARB messages. Sample mode keeps the in-memory path.

- [ ] **Step 1: Failing widget tests:** an expense posts once with the Budget id and amount in minor units; double-tap sends one request; failure keeps the key on retry; `CELL_OVERSPENT` shows the notice; income and both transfer kinds send the right payload; sample mode posts nothing to the API.
- [ ] **Step 2: Run** `flutter test test/record` → FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter analyze && flutter test` → PASS.
- [ ] **Step 5: Commit** `feat(mobile): record and transfer post to the ledger (TKT-07)`.

### Task 10: Language follows the account

**Files:** Modify `apps/mobile/lib/app/locale_controller.dart`, `apps/mobile/lib/features/settings/presentation/settings_screen.dart`, session controller; Test: `apps/mobile/test/settings/locale_sync_test.dart`.

**Interfaces:** Choosing a language in Settings also calls `PATCH /me {locale}` when the user is signed in and not in sample mode (a failure is ignored: the device choice stands). After sign-in, when the device has no stored choice, the app uses `me.locale`. "Follow device" sends the device language (`id` or `en`). The wizard's `profile.locale` is the currently active language.

- [ ] **Step 1: Failing tests:** picking English sends one `PATCH /me` with `{"locale":"en"}`; a failing PATCH keeps English locally; a fresh install with `me.locale = en` shows English; a stored device choice wins over `me.locale`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** `flutter analyze && flutter test` → PASS.
- [ ] **Step 5: Commit** `feat(mobile): the language choice is saved on the account (NFR-I18N-01)`.

### Task 11: Catalog parity and the mobile docs

**Files:** Create `apps/mobile/test/setup/catalog_parity_test.dart` (reads `../api/internal/catalog/catalog.json` relative to the package; compares codes, names, types, currency, budgeted with `institutions.dart`); Modify `docs/HANDOFF.md` (Indonesian: what is connected, what is not: Activity history and period figures wait for TKT-13/14; sample data waits for TKT-31), `docs/spec/16-...` TKT-07 row, `CLAUDE.md` status; regenerate `docs/SIMPUL-SPEC-v1.0.md`.

- [ ] **Step 1: Write the parity test** (it must fail if one side changes alone: assert with a message naming the differing codes).
- [ ] **Step 2: Run** `make lint test` from the repo root → PASS.
- [ ] **Step 3: Commit** `test(mobile): the institution list matches the API catalog` and `docs: handoff for the mobile API connection`.
