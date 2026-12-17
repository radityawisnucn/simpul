# Bills, Wealth and Member cards UI Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use executing-plans to implement this plan task-by-task.

**Goal:** Replace the three "coming soon" routes (`/bills`, `/wealth`, `/cards`) with screens that follow the FigCraft mockups and spec 05 (SCR-M24 to M28, M30 to M32), in light and dark.

**Architecture:** One feature folder each (`features/bills`, `features/wealth`, `features/cards`) with a pure-Dart `domain/` (rules, tested first) and `presentation/` (Riverpod `Notifier` plus screens). The three have no endpoint yet (TKT-16, TKT-20, TKT-21), so per ADR-0022 they keep data in memory behind the controller: a demo user who picked the sample data sees the sample, every other user starts empty and can add items. Replacing the controller body with a repository later does not touch the screens.

**Tech Stack:** Flutter 3.41, Riverpod 3 (`Notifier`), go_router, gen-l10n (`app_en.arb`, `app_id.arb`). No new dependency (CLAUDE.md "Do not").

**Spec:** `docs/spec/05-user-flows-and-screen-inventory.md` 5.7, `docs/spec/02-requirements.md` FR-REC-01..04, FR-CRD-01, `docs/spec/10-business-rules-and-calculations.md`, ADR-0022; mockups S50 to S59 and S60 to S62 in `docs/design/figcraft/simpul-perbandingan.figcraft`.

## Global Constraints

- Money is int64 minor units; never `double` for money, quantities or rates (CLAUDE.md hard rules). Quantities and prices use `int` in minor units / milli-units.
- Every interactive widget has `Semantics(identifier: SemanticsIds.x)` named `screen.element.kind`.
- No hard-coded UI strings: add keys to both `app_id.arb` and `app_en.arb` (`l10n_parity_test` enforces).
- UI terms equal code terms: Wallet, Pocket, Budget, Dana Bebas (ADR-0020). No bank logos.
- Features absent from the spec are not built (ADR-0022): no Space, voice, streak, spending calendar here.
- `humanizer`/`caveman` stay off for code and comments.

## Review Focus

- Month-end due dates: a monthly bill on 31 Jan advances to 28/29 Feb, then back to 31 Mar.
- Marking an overdue bill paid advances exactly one cycle from its due date (FR-REC-03), not from today; a very late bill can stay overdue and the user settles it again.
- Amount of 0 or above `maxAmountMinor` is refused in the form.
- Empty state: a user without sample data sees an empty message and an add action, not a blank page.
- Dark mode: no hard-coded colours; widgets read `Theme.of(context).colorScheme`.

---

### Task 1: Bills domain

**Files:** Create `lib/features/bills/domain/bill.dart`; Test `test/bills/bill_test.dart`.

**Interfaces:**
- Produces: `enum BillKind {expense, income}`, `enum BillCycle {weekly, biweekly, monthly, quarterly, yearly}`, `class Bill` (`id, name, kind, amountMinor, cycle, nextDue, walletName?, budgetName?`, `copyWith`), `DateTime advanceDue(DateTime due, BillCycle cycle)`, `class BillGroups {overdue, soon, later, income}`, `BillGroups groupBills(List<Bill>, DateTime today)`, `int unpaidThisMonth(List<Bill>, DateTime today)`.

- [ ] Write tests: monthly 31 Jan to 28 Feb (2027) and 29 Feb (2028); weekly +7; yearly 29 Feb 2028 to 28 Feb 2029; `groupBills` puts due before today in overdue, 0..30 days in soon, later after that, income apart, each sorted by date; `unpaidThisMonth` sums expense bills due in the calendar month or overdue.
- [ ] Run, see them fail. Implement. Run, see them pass. Commit.

### Task 2: Bills controller and screens

**Files:** Create `lib/features/bills/presentation/{bills_controller,bills_screen,mark_paid_sheet,bill_form_screen}.dart`; Modify `lib/app/router.dart`, `lib/core/semantics_ids.dart`, both `.arb`; Test `test/bills/bills_screen_test.dart`.

**Interfaces:**
- Produces: `billsProvider` (`NotifierProvider<BillsController, BillsState>`), `BillsState{bills, paidMinor}`, `BillsController.markPaid(String id, int amountMinor)`, `.add(Bill)`, `billsClockProvider` (`Provider<DateTime Function()>`).
- Routes: `/bills` (list, S57), `/bills/new` (form, S59). Mark-as-paid is a bottom sheet (S58).

- [ ] Widget tests: sample user sees the four groups and totals; tapping a row opens the sheet, saving moves the row to its next cycle and raises "Sudah dibayar"; empty user sees the empty text; form with amount 0 shows an error and saves nothing; a valid form adds a bill.
- [ ] Implement; verify with `flutter analyze` and the test file; commit.

### Task 3: Wealth domain, controller and screens

**Files:** Create `lib/features/wealth/domain/asset.dart`, `presentation/{wealth_controller,wealth_screen,assets_screen,asset_form_screen}.dart`; Test `test/wealth/*`.

**Interfaces:**
- Produces: `enum AssetClass {stock, fund, gold, crypto, deposit}`, `Asset{id,name,symbol?,klass,quantityMilli,avgPriceMinor,currentPriceMinor,note?}`, `int Asset.valueMinor` (quantity x price, integer math), `int Asset.gainMinor`, `WealthSummary wealthOf(MoneyView, List<Asset>)` (`walletsMinor, investmentsMinor, debtsMinor, netMinor`).
- Routes: `/wealth` (S50), `/wealth/assets` (S55), `/wealth/assets/new` (S56).

- [ ] Tests first: value and gain use integer math (2 lot x 100 x Rp9.700 = Rp1.940.000), gain percent shown with one decimal from integers, net worth = wallets + investments - debts, no `double` in the domain file (grep test).
- [ ] Implement, analyze, commit.

### Task 4: Member cards

**Files:** Create `lib/features/cards/domain/{member_card,barcode}.dart`, `presentation/{cards_controller,cards_screen,card_detail_screen,card_form_screen,barcode_painter}.dart`; Test `test/cards/*`.

**Interfaces:**
- Produces: `enum CodeFormat {code128, ean13, code39}`, `MemberCard{id,name,note?,number,format,colorIndex}`, `String? validateCardNumber(String, CodeFormat)` (BR-40), `List<bool> barModules(String, CodeFormat)`.
- Routes: `/cards`, `/cards/new`, `/cards/:id`.

- [ ] Tests first: EAN13 needs 12 or 13 digits with a valid check digit (`8801227648213` style), Code39 allows `0-9 A-Z - . space $ / + %`, Code128 allows ASCII 32..126, number up to 64 chars; known module patterns for a short Code128 string.
- [ ] QR is in the spec (FR-CRD-01) but drawing it needs either a package (ADR first) or a Reed-Solomon encoder; it stays out of this plan and is listed in the report.
- [ ] Implement, analyze, commit.

### Task 5: Wire up and verify

- [ ] Replace `_soon` routes, update `more_screen` and `tab_shell` expectations, run `flutter gen-l10n && flutter analyze && flutter test`, run the opt-in screenshot test for light and dark, review with `mp-code-review`, update `docs/HANDOFF.md` and the CLAUDE.md status line.

---

### Task 6: Product tour (TKT-34, FR-ONB-15, ADR-0018 R4)

**Files:** Create `lib/features/tour/domain/tour.dart`, `data/tour_store.dart`, `presentation/{tour_controller,tour_overlay,tour_hint}.dart`; Modify `lib/app/app.dart` (overlay in `MaterialApp.router builder`), `record_screen.dart` (hint), `settings_screen.dart` (replay row), `semantics_ids.dart`, both `.arb`; Test `test/tour/*`.

**Interfaces:**
- Produces: `enum TourStep {record, budgets, bills}`, `List<TourStep> tourStepsFor({required bool hasWallets, required bool hasBudgets, required bool hasBills})` (a step with nothing to show is left out), `TourStore {Future<bool> seen(String userId); Future<void> markSeen(String userId)}`, `tourProvider` (`NotifierProvider<TourController, TourState?>`) with `maybeStart()`, `replay()`, `next()`, `skip()`, `startRecording()`, `recordingEnded()`.

- [ ] Tests first: step selection; the tour starts once for a user who has not seen it and never again after Skip or Finish; "Catat" shows the hint on `/add`, saving there shows "Tercatat" on return and leaving without saving shows the same step again; the tour never records by itself; replay from Settings starts it although it was seen; a store that fails means no tour (never a crash).
- [ ] Out of scope: the white spotlight ring around the highlighted rows (T04/T05) and the "Target baru" tile (savings targets are TKT-18).
