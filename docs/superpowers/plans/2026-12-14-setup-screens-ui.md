# Setup Screens UI Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: executing-plans for tasks 1, 2 and 5; subagent-driven-development for tasks 3 and 4. No commits.

**Goal:** A signed-in user who is not onboarded walks the mockup's five setup screens (O02 to O07) with a draft held in memory. Nothing is sent to the server until TKT-07.

**Architecture:** Pure rules in `features/setup/domain/`, one Riverpod `SetupController` as the view model, one screen per route under `/setup/`.

**Spec:** ADR-0020 (step order, hierarchy), ADR-0022 (mockup is the visual reference), `docs/spec/02-requirements.md` FR-ONB-02 to 05, 07, 13, `docs/spec/10` BR-11, BR-41, BR-44, BR-48.

## Global Constraints

- Money is an `int` of minor units (IDR exponent 0, USD 2). Never `double`, not even while parsing.
- Formats (BR-44): id `Rp 1.250.000`, `US$1.250,00`; en `Rp1,250,000`, `$1,250.00`.
- Limits: 1 to 40 accounts counting Pockets; balance 0 to 999,999,999,999 minor; names 1 to 40 characters.
- A Wallet with Pockets holds nothing itself: Pocket amounts must add up to its balance.
- A budgeted Wallet uses the base currency. Tracking Wallets get no budgets.
- Budgets never take more than the Wallet or Pocket holds; the rest is Dana Bebas.
- Strings in both arb files; Semantics ids in `semantics_ids.dart` as `screen.element.kind`; no new packages; no `kIsWeb`; light and dark.
- Institutions show logo-free skins (colour and monogram, `docs/design/skins/README.md`), not card images.

## Review Focus

- Going back and changing a balance or currency after pockets and budgets exist.
- Removing a Wallet or turning pockets off: no orphan budgets.
- Very large amounts and long names: no overflow.
- Keyboard open in the wallet sheet on a small phone.
- Reload or logout in the middle of setup: no crash, no other user's draft.

---

### Task 1: Money and draft rules
`features/setup/domain/{money,setup_draft,institutions}.dart`, `features/setup/presentation/setup_controller.dart`; tests `test/setup/`.

### Task 2: Route guard, step header, step 1 (O02)
`auth_redirect.dart`, `router.dart`, `session_controller.dart`, `simpul_page.dart`, `features/setup/presentation/income_screen.dart`.

### Task 3: Wallets (O03a to O03d)
`wallets_screen.dart`, `wallet_sheets.dart`, `wallet_card.dart`.

### Task 4: Pockets, budgets, summary, done (O04 to O07)
`pockets_screen.dart`, `budgets_screen.dart`, `review_screen.dart`, `done_screen.dart`.

### Task 5: Compare, verify, review
Extend `test/design/screenshot_test.dart`; spec note; one reviewer; Simulator.
