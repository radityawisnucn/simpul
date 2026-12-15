# ADR-0017: Product flow, navigation and v1.0 scope after the app comparison

Date: 2026-12-08. Status: Accepted; the seven onboarding steps are superseded by ADR-0018 and ADR-0020 (D-71). The owner confirmed the BR-46 formula (safe to spend per day) on 2026-12-08.

## Context
The owner compared Simpul's spec with two finance apps on their phone (Monveo and Worthful) and answered 18 questions (`docs/design/comparison/`). The comparison showed three weak points in the spec: history sat two taps deep under "Lainnya", the demo opened empty, and nothing on Home answered "how much can I still spend". Several answers add work to a plan that was already about 46 hours over capacity.

## Decision

Navigation and Home
- Tabs are Home, Amplop, Aktivitas, Kekayaan, with a floating Add button. "Lainnya" opens from the avatar on Home. Accounts are reached from Kekayaan and from that menu.
- Home has four blocks: Free Funds with safe to spend per day (BR-46), envelopes, bills due, recent transactions. Net worth and the IDR/USD toggle live on Kekayaan only; the payday projection moves to Aktivitas.
- Empty states stay plain: no setup checklist.

Entry
- Add transaction shows the amount, account and envelope (last used), with the other fields behind "+" chips. The keypad does arithmetic.
- Quick text entry ("kopi 25k gopay kemarin") ships in v1.0 as a rule-based parser on the device. It only fills the form; the user saves. This is not AI entry, which stays out.
- Offline, a transaction can be kept as a draft on the device. There is no automatic send queue.
- Elapsed time is marked on limit bars, without a "too fast" label.

Onboarding and demo
- The seven steps stay.
- A demo user chooses between sample data and an empty start. Sample data is offered to demo users only, because journals are append-only and a real account could not remove it. (The owner asked for the choice "at onboarding"; limiting it to demo users is the reading recorded here.)

Money features
- CSV export of journals is in v1.0.
- Money lent to friends is recorded as a tracking account named "Piutang". No model change.
- Transfer admin fees are recorded by hand as an expense.
- Credit card accounts in the ledger move to v1.1. They break the rule that an account balance never goes below zero, so they need their own ADR first.

Plan
- Cut now: k6 load test, app lock, local notifications, streaks, calendar, Activity beyond the cashflow chart and history, wealth donut.
- Removed from the cut list: demo workspace, onboarding steps 5 and 7.
- Beta moves to 2027-05-31 and public release to 2027-07-31.

Design
- The branch `tkt-00-design-system` (ADR-0014, D-55 to D-61) is the base for the design system. Its layouts are reworked to match this ADR, then it is merged.

## Consequences
- The hours behind the new dates are rough estimates (about 91 hours added, about 60 saved by cuts); the monthly check in 16.1 still applies.
- Merging `tkt-00-design-system` will conflict in Parts 12 and 18. This ADR wins on navigation and Home content: it replaces the four tabs of D-61 and keeps D-56's Free Funds hero while dropping the net worth row. D-61's visual style and D-57's undo SnackBar are untouched.
- New work: TKT-31 (demo sample data), TKT-32 (quick text entry), TKT-33 (CSV export).
- Stories (Part 4), test cases (Part 14) and traceability (Part 19) are updated by the ticket that builds or drops each item, not here.

## Alternatives
Keep the original dates and apply the whole cut list (rejected: loses the demo and two onboarding steps and still overruns). Move quick text entry to v1.1 (rejected by the owner). Three-step onboarding with a checklist (rejected by the owner). Credit cards in v1.0 (rejected: schedule and ledger invariant).
