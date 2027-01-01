# ADR-0044: One way to add, one filter row, member cards as tickets

Date: 2026-12-26. Status: Accepted (owner's feedback in chat on 2026-12-26 after trying ADR-0042; what the owner left open is the implementer's). Changes ADR-0042 (items 4, 7 and 8) and ADR-0043 (item 2). Adds D-118.

## Context
Trying the last version, the owner found: two places to add things on Wallet that do not say what they add; a form for a new Wallet that looks nothing like the one in setup; member cards out of place among the money; two buttons for one choice on Activity, with a filter chip that lay on top of another; a chart that ignored the type filter; and more half-height sheets than they like.

## Decision
1. **Wallet has one "Add"**, the dashed card at the end. It asks what: a Wallet, an investment or debt, or a member card. The arrow beside the total goes. An open group of assets keeps its own "Add".
2. **A new Wallet is added with the sheets of setup**: the grid of banks with their cards and a search, then the card with its look, type, name, balance and currency. The old form is gone.
3. **Member cards leave the money.** Wallet's title menu gets "Member cards" under a line. It shows them as tickets in the deck of the goals: the front one has its code ready to scan, with arrows and dots below. The Home tile leads there. The list behind More stays.
4. **Activity has one row of filters**: which Wallet, and which type, two buttons that look alike in a row that scrolls. The arrows and the swipe go.
5. **The chart follows the type**: spending by category (also under "All types"), income by category, or transfers by where they went. `GET /reports/categories` takes `type` (`EXPENSE` by default, or `INCOME`) and `GET /journals` takes `earnedOn`, the mirror of `spentOn`. Transfers are added up in the app from the month's journals.
6. **Chart or search**: the button beside the title turns the chart into a search field for the notes, with the same two filters, and back.
7. **In the chart, a tap on the ring highlights; a tap on a row opens** its transactions. That sheet can be pulled up to the full height.
8. **A transaction and its edit form are full pages again.** Sheets stay for a choice or a short list.
9. **The tiles on Home can be put in any order** in the sheet that picks them.
10. The dots on Welcome are as close together as those under the goals.

## Consequences
- No migration. `type` and `earnedOn` are optional, so older apps keep working.
- Search looks in notes only, as `q` always has. A transaction without a note is found by its filters.
- Transfers in another currency than the base one are left out of the ring, and the note under it says how many.
