# ADR-0046: Bills as a calendar of marks, report sheets on Overview, a Space menu, one purple

Date: 2026-12-26. Status: Accepted (owner's feedback in chat on 2026-12-26, with a subscription calendar on Dribbble as the reference; what the owner left open is the implementer's). Changes ADR-0043 (items 3, 5 and 7), ADR-0042 (the dark groups of Wallet), ADR-0032 (where the tiles of Overview lead) and ADR-0030 (the sheet of Spaces). Adds D-120.

## Decision
1. **The calendar is the page.** Each day is a tile: a mark per bill (its letter on its colour) above the number, and "+2" when more fall on it. Paid is pale, late has a red dot. The thread of ADR-0043 goes: two pictures of one month were one too many.
2. **A day opens what is on it.** One bill opens its detail; several open a small floating list with their total above and the date below. A day without a bill does nothing. The page no longer turns into a day.
3. **The switch above the calendar reads as what it shows**: the month's name and the year, not "monthly" and "yearly". The year is twelve tiles with what each month asks; a tile opens that month. Arrows step by a month or a year. Time before today is not offered (ADR-0043).
4. **Below it, a list or cards.** The cards are the plain brushed-metal card of Wallet in the bill's colour, stacked. The choice holds while the app is open.
5. **Detail, adding and editing a bill are sheets.** The detail carries what the row's menu did: mark as paid, change, pause, delete.
6. **Overview starts at the top**: a small title beside the back button. Its tiles for Budgets, categories, the trend and the cash flow open a report in a sheet and leave the user where they were; the Budget sheet still leads to all Budgets. `/report` is a sheet everywhere.
7. **The avatar drops a menu down** instead of a sheet: who is signed in and in which Space, the other Spaces, a new one, and More.
8. **Groups on Wallet have one colour, open or closed**: the card surface. They no longer flash when pressed, because the flash covered the card and not the tab that belongs to it.
9. **One purple per theme**: `navActive` follows `primary` (amethyst/500 in light, amethyst/400 in dark, where 500 does not reach 3:1). `chip` becomes neutral grey, and so do the pills on Wallet. A lighter purple stays where it carries meaning: the save slider on a goal, a chart's parts, the tint behind the total on Home.

## Consequences
- App only: no contract change and no migration.
- The tokens change in FigCraft first and are exported again.
- Settling a bill takes one tap more than before, by way of the detail.

## Alternatives
- Brand logos in the calendar, as the reference has: ADR-0021 allows none.
- A menu of months behind the title: the year view already is that menu, with figures.
- amethyst/500 in dark too: 2.4:1 on the page, too dim for rings and icons.
