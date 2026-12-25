# ADR-0018: Account-first setup, budgets with deadlines, and a product tour

Date: 2026-12-08. Status: Accepted 2026-12-11 (owner confirmed readings R1 to R5 as written; `docs/spec` updated in the same change, D-71). Steps 3 and 4 below were replaced by the ADR-0020 order (Wallet, Pocket, Budget); the budget types, rules R1 to R5 and the tour stand. Changed in part by ADR-0034: the account comes after the review.

## Context
ADR-0017 kept the seven onboarding steps. The owner then walked through Worthful's first run: pick a currency, add the card used most, pick monthly bills with their due days, and land on Home. The owner asked Simpul to work the same way: choose an account first, then say what its money is for, each with a deadline, and to add a product tour.

Two things differ from Worthful. Its monthly budget is set per category, not per card; only bills are asked for after the card. Simpul can tie a budget to an account because a budget is a cell, (account, envelope) (ADR-0004). And Simpul's journals are append-only, so a tour cannot ask for throwaway transactions.

Mockups: FigCraft page `9 Simpul setup v2 + tur`, screens B01 to B10, T01 to T06 and C01 to C04 (local file, not in git).

## Decision

### Onboarding: four steps
1. Language, base currency, timezone.
2. Income frequency and payday.
3. Add an account: type (Bank, E-wallet, Cash), institution monogram, name, balance, color. A preview card follows the input. At least one account.
4. "What is the money in this account for?": pick envelope presets or create one, then set each one up. Afterwards the user adds another account or goes to the review.

The review comes before saving. Its confirm button sends `POST /onboarding/complete`, which stays one atomic, idempotent call (FR-ONB-09). The draft survives backgrounding and reload (FR-ONB-12).

Each budget is one of three types. All fit the current schema.

| Type in the app | Deadline | What is stored |
| --- | --- | --- |
| Spending limit | end of the day, week or month | envelope kind NEEDS or WANTS, `budget_period`, `budget_limit_minor`, plus an allocation to the cell |
| Bill | day of the month (BR-36 clamps short months) | envelope kind NEEDS without a limit, a MONTHLY expense `recurring_item` on this account and envelope, plus an allocation |
| Saving | target date | envelope kind SAVINGS, `target_minor`, `target_date`, plus an allocation; the app shows the contribution per period (BR-29) |

- **(R1)** Limit, target and kind belong to the envelope, which is shared by all accounts. They are asked once. Picking the same envelope for a second account asks only for the amount taken from that account.
- A preset carries its envelope kind. A custom envelope asks for Needs or Wants unless the type is Saving.
- The monthly choice reads "Until payday" when income is monthly and "Monthly" otherwise (BR-23).
- **(R2)** The wizard does not allow allocating more than what is left in the account. Money not allocated stays in Free Funds.
- Currency and the budgeted flag are prefilled from the catalog and can be changed (FR-ONB-05). A tracking account skips step 4.
- **(R3)** Assets leave onboarding. The tour's last screen and Kekayaan lead to them. Bills are no longer a separate step.
- Setup does not ask about reminders: local notifications are cut (D-66).

### Product tour
- Three steps on the user's own data, after onboarding or after a demo user takes sample data: record an expense, envelopes and their deadlines, bills and "Paid".
- Every step can be skipped, and the whole tour can be replayed from Settings.
- **(R4)** The tour never creates a journal by itself and never requires one. Recording during step 1 is an ordinary transaction, undone the ordinary way.
- A step with nothing to show is left out (no bills means two steps).
- Whether the tour was seen is stored on the device with `flutter_secure_storage`, which the app already uses. No server field.
- The overlay uses Flutter's own overlay widgets. No tour package.

### Try without an account
Before starting a demo, a sheet states what a demo is: stored on the Simpul server, deleted after 24 hours (FR-AUTH-09), and it cannot be turned into a permanent account (BR-42).

### Account detail
- A card header, then the cells of this account with their deadlines, then history (FR-ACC-03). The menu holds Edit, Adjust balance, Transfer and Archive.
- Edit changes name, institution and color. Type and currency are fixed, and the opening balance is corrected with Adjust balance (FR-ACC-04, FR-ACC-06).
- **(R5)** The header also shows this period's opening balance, money in and spent. `GET /accounts/{id}` does not return these, so the contract gains them.

## Consequences
- On acceptance: update FR-ONB-02 to FR-ONB-08, flow F-02, SCR-M05 to SCR-M11, US-10 to US-12, TKT-07, the decision log (a new entry replacing the seven-step part of D-65) and Part 9; mark ADR-0017 as partly superseded.
- The contract for `POST /onboarding/complete` must include `targetMinor` and `targetDate` on envelopes; the sample in Part 9 does not show them. `assets` is sent empty.
- New ticket TKT-34, product tour. Rough estimate, not a plan: tour 8 to 12 hours, account period figures 3 to 4, demo sheet 1 to 2. Step 4 is assumed to cost about what the old steps 6 and 7 did. M3 to M6 already carry no buffer.
- The demo sheet's copy has to change if demo upgrade is ever added.
- Mockup gap: B04 does not yet show the currency and budgeted controls.
- Not covered here: voice entry, card artwork, member card layout and the accent colors. Each needs its own decision before code.

## Alternatives
- Keep the seven steps and only restyle them (rejected: the owner asked for the account-first order).
- Ask for budgets per category, as Worthful does (rejected: it loses which account holds the money).
- A "Get started" checklist on Home, as Worthful has (not chosen: ADR-0017 keeps empty states plain).
- A tour with sample transactions on a real account (rejected: they could not be removed).
