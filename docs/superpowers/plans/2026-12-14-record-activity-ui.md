# Record, Activity, Transfer and Budgets (UI only) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A user can record spending and income, move money, and see the history and Budgets, against the in-memory data.

**Architecture:** An append-only in-memory journal (`journalProvider`) is folded over the base money view (setup draft or sample data), so balances are derived, as with the real ledger. The API replaces both later (TKT-10 to TKT-14).

**Tech Stack:** Flutter, Riverpod, go_router. No new dependency.

**Spec:** `docs/spec/05` (SCR-M19 to M23, M29), `docs/spec/10` (BR-01, BR-03, BR-04, BR-26), FR-TXN-01/02/12, FR-TRF-01/02/04. Mockups S24 to S27, S37, S38, S40 to S42, S47.

## Global Constraints

- Money is int minor units. No double, also not in the keypad.
- Every interactive widget has `Semantics(identifier: SemanticsIds.x)`; strings go to both ARB files.
- UI words: Wallet, Pocket, Budget, Dana Bebas.

## Review Focus

- An amount above the account balance is rejected, a Budget may go below zero (BR-03).
- A Wallet with Pockets never takes a posting itself.
- A transfer is neither spending nor income.
- Transfer to the same place is rejected (FR-TRF-04); between currencies is not offered yet.
- A tracking Wallet has no Dana Bebas and no Budgets.

## Out of this plan

Date and category pickers, quick text entry, undo and reversal, FX transfer, Activity summary, search and filters, Budget create/edit and cover-shortfall, ratio card. Each needs the API or its own slice.

---

### Task 1: Journal

**Files:** Create `lib/features/money_view/journal.dart`; modify `money_view.dart`, `money_view_provider.dart`; test `test/money_view/journal_test.dart`.

**Produces:** `typedef Place = ({String walletId, String? pocket, String? budget})`; `Entry({Place? from, Place? to, required int amountMinor, required String title, required String detail})`; `EntryError? checkEntry(MoneyView, Entry)` with `amount, insufficient, samePlace, currency`; `MoneyView applyEntry(MoneyView, Entry)`; `journalProvider.add(Entry)`.

- [ ] Tests: expense, income, transfer, each rejection, tracking Wallet, totals. Watch them fail.
- [ ] Implement; `flutter test`; commit.

### Task 2: Keypad arithmetic

**Files:** Create `lib/features/money_view/calc.dart`; test `test/money_view/calc_test.dart`.

**Produces:** `int? evaluate(String expression)`: digits and `+ − × ÷`, `×÷` first, division rounds half up, trailing operator ignored, null on divide by zero or above `maxAmountMinor`.

- [ ] Test, fail, implement, pass, commit.

### Task 3: Record screen (`/add`)

**Files:** Create `lib/features/record/presentation/{record_screen,keypad,place_sheet}.dart`; modify router, ARB, semantics ids; test `test/record/record_test.dart`.

- [ ] Widget test: record Rp25.000 of Makan, Home and the Wallet show the new numbers; over-limit warns but saves; over balance blocks. Fail, implement, pass, commit.

### Task 4: Activity (`/activity`)

**Files:** Create `lib/features/activity/presentation/activity_screen.dart`; test `test/activity/activity_test.dart`.

- [ ] History grouped by day, newest first; empty state. Test, implement, commit.

### Task 5: Transfer (`/transfer`)

**Files:** Create `lib/features/record/presentation/transfer_screen.dart`; test `test/record/transfer_test.dart`.

- [ ] Between Budgets and between Wallets, review step, then confirm. Test, implement, commit.

### Task 6: Budgets (`/budgets`, `/budgets/:name`)

**Files:** Create `lib/features/budgets/presentation/{budget_list_screen,budget_detail_screen}.dart`; test `test/budgets/budgets_test.dart`.

**Produces:** `List<Envelope> envelopesOf(MoneyView)`: one per Budget name, summed over its cells (BR-26).

- [ ] Test, implement, commit.

### Task 7: Simulator and spec

- [ ] Walk the flows in Safari on the Simulator; update the route table in `docs/spec/05`; commit.
