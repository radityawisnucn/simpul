# TKT-11 Transfers Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use subagent-driven-development (recommended) or executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Move money between Budgets inside one Wallet and between two same-currency Wallets/Pockets through the ledger, with idempotency, and prove it under concurrency and random operations.

**Architecture:** Two new `ledger.Service` methods built from the existing helpers in `internal/ledger` (`begin`, `insertJournal`, `post`, `addBalance`, `envelopeFor`, `lockLeaf`). Two new contract operations and handlers that mirror `httpapi/journals.go`. FX transfers stay out (TKT-19); the mobile review sheet is wired in the mobile API-integration track, not here.

**Tech Stack:** Go 1.x, Gin + oapi-codegen strict server, pgx + sqlc, goose, testcontainers Postgres 16.

**Spec:** `docs/spec/02-requirements.md` (FR-TRF-01, FR-TRF-02, FR-TXN-09), `docs/spec/10-business-rules-and-calculations.md` (BR-02, BR-03, BR-04, BR-13, BR-14), `docs/spec/04-personas-stories-acceptance-criteria.md` (US-20), `docs/spec/09-api-contract.md` (`POST /transfers/envelope`, `POST /transfers/account`, 9.4 error codes), `docs/spec/14-qa-strategy.md` (TC-API-015, TC-API-040, Go concurrency and Go property rows), `docs/spec/08-data-schema.md` (INV-1 to INV-9).

## Global Constraints

- Money is int64 minor units; never float.
- Only `internal/ledger` writes postings, balances and cells, inside one transaction (via `idempotency.Run`), after locking every involved account row with `LockAccountsByID` (ascending id, `FOR UPDATE`). Cells are never locked separately.
- Lock order: idempotency key, user row (demo only, `begin`), accounts, then plain reads (envelopes).
- Every journal-creating endpoint requires `Idempotency-Key` (428 without it; same key + same body replays 201; same key + other body 422 `IDEMPOTENCY_KEY_REUSED`).
- `amountMinor` 1 to 999,999,999,999 (`ledger.MaxAmountMinor`); `occurredAt` required, between now − 5 years and now + 5 minutes; `note` trimmed, ≤ 140 runes, null when empty. Reuse `Service.validate`.
- Every query filters by `user_id`; foreign ids are 404 `NOT_FOUND`.
- Contract first: edit `packages/contract/openapi.yaml`, run `make generate`, never edit generated code.
- Demo users stop at 500 journals (`insertJournal` already does this).
- Docs in English; update `docs/spec` in the same branch.

## Decisions taken here (record as D-73 in spec 18, "pending owner review")

D-72 is taken by the TKT-10 defaults once `main` (which now holds ADR-0018/0019 as D-71) is merged into `tkt-10-ledger-core`.

1. `POST /transfers/account` with the same account on both sides is 400 `SAME_SOURCE_AND_TARGET`; moving between Budgets of one account is `/transfers/envelope`.
2. A budgeted source without `fromEnvelopeId` takes from Free Funds (same as an expense). Target without `toEnvelopeId` (BR-14): the source envelope when both sides are budgeted, Free Funds when only the target is budgeted, none on a tracking target.
3. `CELL_OVERSPENT` is returned when the source cell ends below zero (cells may go negative, BR-03).
4. Different currencies are 400 `CURRENCY_MISMATCH` until FX transfers land (TKT-19).
5. Both endpoints answer with `TransferResult`: the journal, every touched account balance, every touched cell, warnings.

## Review Focus

1. A Wallet that has Pockets on either side → 409 `ACCOUNT_HAS_POCKETS`, nothing written (INV-9).
2. Tracking → budgeted transfer without `toEnvelopeId` lands in the target's Free Funds cell.
3. Budgeted → tracking with `toEnvelopeId` → 400 `ENVELOPE_NOT_ALLOWED`.
4. Archived target Budget or archived target account → 409 `ARCHIVED`, nothing written.
5. Two transfers crossing A→B and B→A at once never deadlock (ascending lock order) and keep the total.

---

### Task 1: Envelope transfer in the ledger

**Files:**
- Create: `apps/api/internal/ledger/transfer.go`
- Modify: `apps/api/internal/ledger/errors.go` (add `ErrSameSourceAndTarget`, `ErrCurrencyMismatch`)
- Test: `apps/api/internal/ledger/transfer_test.go` (package `ledger_test`, reuse helpers from `ledger_test.go`: `setup`, `newUser`, `newAccount`, `newEnvelope`, `freeFunds`, `balance`, `cell`, `journals`, `wantClean`, `noKey`, `entry`)

**Interfaces:**
- Produces:
  ```go
  var ErrSameSourceAndTarget = errors.New("transfer source and target are the same")
  var ErrCurrencyMismatch   = errors.New("transfer accounts have different currencies")

  type EnvelopeTransferInput struct {
      AccountID, FromEnvelopeID, ToEnvelopeID uuid.UUID
      AmountMinor int64
      OccurredAt  time.Time
      Note        *string
  }
  // TransferResult is stored as the idempotent response.
  type TransferResult struct {
      Journal  Journal
      Accounts []AccountBalance // ascending account id
      Cells    []CellBalance    // posting order: source first
      Warnings []string         // never nil
  }
  func (s *Service) EnvelopeTransfer(ctx context.Context, userID uuid.UUID, key idempotency.Key, in EnvelopeTransferInput) (TransferResult, error)
  ```

- [ ] **Step 1: Write the failing tests** in `transfer_test.go`:
  - `TestEnvelopeTransfer_MovesBetweenCellsAndKeepsTheBalance`: budgeted account, income 600,000 (Free Funds); transfer 200,000 Free Funds → Food. Assert `cell(FreeFunds)=400_000`, `cell(Food)=200_000`, `balance=600_000`, journal type `ENVELOPE_TRANSFER`, two postings `-200_000` (Free Funds) then `+200_000` (Food), `res.Accounts == []{acc, 600_000}`, `len(res.Cells)==2`, `res.Warnings` empty, `wantClean`.
  - `TestEnvelopeTransfer_OverdrawnSourceCellWarns`: income 100,000; transfer 150,000 Food → Savings with Food at 0 → succeeds, `cell(Food) = -150_000`, warnings `["CELL_OVERSPENT"]`, balance unchanged.
  - `TestEnvelopeTransfer_Rejects` (table): same envelope both sides → `ErrSameSourceAndTarget`; tracking account → `ErrEnvelopeNotAllowed`; archived target Budget → `ErrArchived`; other user's envelope → `ErrNotFound`; Wallet with a Pocket → `ErrAccountHasPockets`; amount 0 → `*auth.ValidationError` on `amountMinor`. Each case asserts `journals(user)` unchanged.

- [ ] **Step 2: Run** `cd apps/api && go test ./internal/ledger -run EnvelopeTransfer` → FAIL (undefined).

- [ ] **Step 3: Implement `EnvelopeTransfer`.** Validate with `s.validate("TRANSFER", EntryInput{AmountMinor, OccurredAt, Note})` and reject equal envelope ids before the transaction. Inside `idempotency.Run`: `begin` → `lockLeaf` → tracking account is `ErrEnvelopeNotAllowed` → `envelopeFor` for both ids (it rereads `is_archived` after the lock) → `insertJournal(..., "ENVELOPE_TRANSFER", ...)` → `post` source (−) then target (+). No `addBalance`. Warn `CELL_OVERSPENT` when the source cell is below zero. Wrap errors as `fmt.Errorf("ledger: envelope transfer: %w", err)`.

- [ ] **Step 4: Run** `go test ./internal/ledger` → PASS (old tests too).

- [ ] **Step 5: Commit** `feat(api): envelope transfer in the ledger (TKT-11)`.

### Task 2: Account transfer in the ledger

**Files:**
- Modify: `apps/api/internal/ledger/transfer.go`, `apps/api/internal/ledger/ledger.go` (generalise `lockLeaf` to `lockLeaves`)
- Test: `apps/api/internal/ledger/transfer_test.go`

**Interfaces:**
- Consumes: `TransferResult`, `ErrSameSourceAndTarget`, `ErrCurrencyMismatch` from Task 1.
- Produces:
  ```go
  type AccountTransferInput struct {
      FromAccountID  uuid.UUID
      FromEnvelopeID *uuid.UUID
      ToAccountID    uuid.UUID
      ToEnvelopeID   *uuid.UUID
      AmountMinor    int64
      OccurredAt     time.Time
      Note           *string
  }
  func (s *Service) AccountTransfer(ctx context.Context, userID uuid.UUID, key idempotency.Key, in AccountTransferInput) (TransferResult, error)
  // lockLeaves locks ids in one LockAccountsByID call (ascending id) and returns them in the order given;
  // any missing id is ErrNotFound, then each row gets lockLeaf's archived and Pocket checks.
  func lockLeaves(ctx context.Context, q *store.Queries, userID uuid.UUID, ids ...uuid.UUID) ([]store.Account, error)
  ```
  `lockLeaf` becomes a one-line call to `lockLeaves`.

- [ ] **Step 1: Write the failing tests:**
  - `TestAccountTransfer_KeepsTheEnvelope` (US-20 / TC-API-015 at service level): two budgeted accounts Jago and BCA, Food envelope; income 600,000 on Jago, envelope transfer 600,000 Free Funds → Food on Jago; account transfer 200,000 Jago·Food → BCA with `ToEnvelopeID` nil. Assert Jago·Food 400,000, BCA·Food 200,000, Food total unchanged at 600,000, Jago balance 400,000, BCA 200,000, journal `ACCOUNT_TRANSFER` with two postings summing to 0, `res.Accounts` sorted by id, `wantClean`.
  - `TestAccountTransfer_TargetEnvelopeDefaults` (table, BR-14): tracking → budgeted lands in target Free Funds; budgeted → tracking has no target envelope; budgeted source without `FromEnvelopeID` takes source Free Funds.
  - `TestAccountTransfer_Rejects` (table): same account → `ErrSameSourceAndTarget`; IDR → USD account (insert with `currency='USD'`, `is_budgeted=false`) → `ErrCurrencyMismatch`; above source balance → `ErrInsufficientFunds`; `ToEnvelopeID` on tracking target → `ErrEnvelopeNotAllowed`; archived target account → `ErrArchived`; Wallet with Pocket on either side → `ErrAccountHasPockets`; other user's account → `ErrNotFound`. Each asserts balances and `journals(user)` unchanged.
  - `TestAccountTransfer_PocketToPocket`: two Pockets of one Wallet transfer 50,000 → succeeds (Pockets are leaves).

- [ ] **Step 2: Run** `go test ./internal/ledger -run AccountTransfer` → FAIL.

- [ ] **Step 3: Implement `lockLeaves` and `AccountTransfer`.** Before the transaction: `validate`, then equal account ids → `ErrSameSourceAndTarget`. Inside `idempotency.Run`: `begin` → `lockLeaves(from, to)` → currency differs → `ErrCurrencyMismatch` → resolve the source envelope with `envelopeFor(from, in.FromEnvelopeID)`. Resolve the target envelope: if `in.ToEnvelopeID == nil` and both are budgeted, use the source envelope; otherwise `envelopeFor(to, in.ToEnvelopeID)` (nil → Free Funds or none). Then `insertJournal("ACCOUNT_TRANSFER")` → `post` source (−) and target (+) → `addBalance(from, −amount)` first (returns `ErrInsufficientFunds`) → `addBalance(to, +amount)`. Warn `CELL_OVERSPENT` when the source cell is below zero.

- [ ] **Step 4: Run** `go test ./internal/ledger` → PASS.

- [ ] **Step 5: Commit** `feat(api): same-currency account transfer in the ledger (TKT-11)`.

### Task 3: Contract and HTTP endpoints

**Files:**
- Modify: `packages/contract/openapi.yaml`; generated `apps/api/internal/httpapi/api.gen.go` and `packages/api_client_dart/**` via `make generate`
- Create: `apps/api/internal/httpapi/transfers.go`, `apps/api/internal/httpapi/transfers_http_test.go`
- Modify: `apps/api/internal/httpapi/journals.go` (interface), `apps/api/internal/httpapi/errors.go` (two codes), any fake implementing `JournalService` in tests

**Interfaces:**
- Consumes: `ledger.Service.EnvelopeTransfer`, `ledger.Service.AccountTransfer`, `ledger.TransferResult`, the two new errors.
- Produces (contract):
  - `POST /transfers/envelope` (`operationId: createEnvelopeTransfer`, tag `transfers`, `x-requires-onboarded: true`, params `XClient` and `IdempotencyKey`), body `EnvelopeTransferCreate` = `{accountId, fromEnvelopeId, toEnvelopeId, amountMinor, occurredAt, note?}`, all required except `note`.
  - `POST /transfers/account` (`operationId: createAccountTransfer`), body `AccountTransferCreate` = `{fromAccountId, fromEnvelopeId?, toAccountId, toEnvelopeId?, amountMinor, occurredAt, note?}` (envelope ids nullable).
  - 201 `TransferResult` = `{journal: Journal, balances: {accounts: AccountBalance[], cells: CellBalance[]}, warnings: ["CELL_OVERSPENT"][]}`; responses 400, 401, 403, 404, 409, 422, 428 as `Problem`, like `/journals/expense`.
  - `Journal.type` enum gains `ENVELOPE_TRANSFER` and `ACCOUNT_TRANSFER`.
  - `JournalService` gains `EnvelopeTransfer` and `AccountTransfer` with the ledger signatures.
  - `errors.go`: `ErrSameSourceAndTarget` → 400 `SAME_SOURCE_AND_TARGET`; `ErrCurrencyMismatch` → 400 `CURRENCY_MISMATCH`.

- [ ] **Step 1: Edit `openapi.yaml`** as above, then run `make generate` from the repo root. Expected: `api.gen.go` and the Dart client change; `go build ./...` fails only because `server` lacks the two methods.

- [ ] **Step 2: Write the failing HTTP tests** in `transfers_http_test.go`, reusing `newAuthEnv`, `onboardedUser`, `fundedWallet`, `newBudget`, `wantProblem`, `decode`, `occurredNow` from the existing `httpapi_test` files:
  - `TestTransfersHTTP_RequireAuthAndOnboarding`: both paths → 401 `UNAUTHENTICATED` without a token, 403 `ONBOARDING_REQUIRED` for a fresh user.
  - `TestAccountTransferHTTP_US20` (TC-API-015): numbers as Task 2's US-20 test through the router; 201 body has `journal.type == "ACCOUNT_TRANSFER"`, two `balances.accounts`, two `balances.cells`, `warnings == []`.
  - `TestEnvelopeTransferHTTP_Created`: 201, `journal.type == "ENVELOPE_TRANSFER"`, account balance unchanged.
  - `TestTransfersHTTP_IdempotencyKey`: no key → 428; same key + same body twice → same journal id and one journal; same key + other amount → 422 `IDEMPOTENCY_KEY_REUSED`.
  - `TestTransfersHTTP_ErrorCodes`: same account → 400 `SAME_SOURCE_AND_TARGET`; same envelope → 400 `SAME_SOURCE_AND_TARGET`; IDR → USD → 400 `CURRENCY_MISMATCH`; above balance → 409 `INSUFFICIENT_FUNDS`; foreign account id → 404 `NOT_FOUND`; amount 0 → 400 `VALIDATION_FAILED`.

- [ ] **Step 3: Implement `CreateEnvelopeTransfer` and `CreateAccountTransfer`** in `transfers.go`, mirroring `CreateExpense`: `idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/transfers/…", b)`, call the service, map with `toTransferResult(ledger.TransferResult) TransferResult`. Add the two error cases to `errors.go`.

- [ ] **Step 4: Run** `cd apps/api && go test ./... && golangci-lint run` → PASS.

- [ ] **Step 5: Commit** in two commits: `feat(contract): transfer endpoints, Dart client regenerated (TKT-11)`, then `feat(api): /transfers endpoints (TKT-11)`.

### Task 4: Concurrency and property tests

**Files:**
- Modify: `apps/api/internal/ledger/ledger_test.go` (replace `TestRandomIncomeAndExpenseReconcile`)
- Test: `apps/api/internal/ledger/transfer_test.go`

**Interfaces:**
- Consumes: `Income`, `Expense`, `EnvelopeTransfer`, `AccountTransfer`, `Reconcile`.

- [ ] **Step 1: Write `TestAccountTransfer_CrossedTransfersNeitherDeadlockNorLeak`** (TC-API-040): three budgeted accounts A, B, C, each with income 1,000,000. Start 100 goroutines (`wg.Go`, like `TestExpense_ManyAtOnceNeverOverdraw`). Goroutine i transfers `rng`-free fixed amounts around the ring (i%3: A→B, B→A, B→C, C→A, …), 10,000 to 400,000, with `noKey`. Each call either succeeds or returns `ErrInsufficientFunds`; any other error (a Postgres 40P01 deadlock included) fails the test. Wrap it in a `context.WithTimeout` of 30 s. Assert the sum of the three balances is 3,000,000, each balance is ≥ 0, and `wantClean`.

- [ ] **Step 2: Replace `TestRandomIncomeAndExpenseReconcile` with `TestRandomOperationsReconcile`**: two budgeted IDR accounts, one tracking IDR account, two envelopes. Run 1,000 operations chosen at random among income, expense, envelope transfer (budgeted only), and account transfer (distinct accounts). Keep a `want` balance per account, updated only on success; `ErrInsufficientFunds` is allowed. Run it as subtests `seed=fixed` (`rand.NewPCG(1, 2)`) and `seed=random` (log the seed with `t.Logf` so a failure can be replayed). Assert balances equal `want` and `wantClean`. Allocation, reversal, amend and adjust join this test in TKT-12 and TKT-15 (leave one comment saying so).

- [ ] **Step 3: Run** `go test -race ./internal/ledger -run 'Crossed|RandomOperations' -count=3` → PASS.

- [ ] **Step 4: Commit** `test(api): crossed-transfer concurrency and random-operation property tests (TKT-11)`.

### Task 5: Spec and handoff sync

**Files:**
- Modify: `docs/spec/09-api-contract.md` (the `POST /transfers/envelope` body, a "TKT-11 builds" paragraph like the TKT-10 one: same-currency only, `CURRENCY_MISMATCH` until TKT-19, defaults of D-73, response shape, error codes)
- Modify: `docs/spec/16-delivery-plan-tickets-risks.md` (TKT-11 row: add "Not here: FX transfer (TKT-19), mobile review sheet wiring (mobile API track), allocation/reversal/amend/adjust in the property test (TKT-12, 15)")
- Modify: `docs/spec/18-decision-log-assumptions-backlog.md` (add D-73 with the five decisions above, "owner, pending")
- Modify: `docs/HANDOFF.md` (TKT-11 section: review line-by-line list, deferred table)
- Regenerate: `docs/SIMPUL-SPEC-v1.0.md` with the repo's generator (find it with `grep -rn SIMPUL-SPEC Makefile scripts 2>/dev/null`)

- [ ] **Step 1: Edit the docs** as listed.
- [ ] **Step 2: Run** `make lint test` from the root → PASS (API and Flutter).
- [ ] **Step 3: Commit** `docs: TKT-11 spec sync, D-73, handoff`.
