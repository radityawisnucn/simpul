# ADR-0043: The spending behind a category, and bills as one month

Date: 2026-12-26. Status: Accepted (owner asked for it in chat on 2026-12-26 and pointed at a reference on X; what the owner left open is the implementer's). Extends ADR-0028 and ADR-0042. Adds D-116 and D-117.

## Context
The chart on Activity says how much went to a category, not which transactions those were. `GET /journals` can filter by account, Budget, type, days and note, but not by category, and a list item carries no category.

The owner could not find recurring bills. They open from a tile on Home that first shows a list of seven days, from Overview and from More. The page has two views, coloured cards and a calendar, and neither says at a glance on which days money leaves.

## Decision
1. **`GET /journals` takes `spentOn`**: category codes with commas between them, and `none` for spending without one. It lists what BR-49 counts under those categories: EXPENSE journals and their reversals, under the category the original has now. It combines with the other filters, so `accountId` that is not the user's stays 404. A code that does not exist matches nothing.
2. **A part of the chart opens a sheet**, from the ring or the legend: the figure of the chart, then the transactions by day as on Activity, each with its Wallet, of the account the chart is on. "Other" first lists its categories, each opening its own sheet. The figure is the chart's own, read from the same report, so the two cannot differ. Rows on an archived account cannot be drawn; the sheet says how many there are.
3. **Bills are one page about one month**, no longer two views. From the top: what is left to pay, a thread of the month with a knot on each due day (its height is the amount), the calendar with the due days filled, and the list. Picking a day, on the calendar or by dragging along the thread, turns the figure and the list into that day. Below: what comes later, regular income, what is paused.
4. **A bill says when it returns** ("Tiap tanggal 5", "Tiap Senin") beside when it is due next. A bill paid this month stays listed as paid, on the day it was paid.
5. **Where it is found**: the Home tile opens the page at once and the + menu can add a bill. Overview and More keep theirs. The form stays a page: ADR-0044 keeps sheets for a choice or a short list. A "coming up" row on Activity was planned and left out, because ADR-0044 cleared that screen to one row of filters, a chart and the history.
6. What is left this month counts every due date in it and every one missed before it, as BR-46 does for safe to spend: a weekly bill counts four or five times, one two months late counts for each. The list has one row for it, with "4 ×" before the amount.
7. A bill keeps its colour on the thread, in the calendar and in the list; paid is pale, late is the error colour. Months before the current one are not offered.

## Compared
| | Reference (X) | Another finance app | Simpul |
| --- | --- | --- | --- |
| Month | wave, calendar and list in one page | cards, calendar in a second view | one page |
| Reading a day | drag the wave or tap a day, the figure follows | tap a day, a list below | the first |
| Who | brand logos | coloured cards | a colour and an initial per bill: no other logos (ADR-0021) |
| Left, paid, total | one line | a card with three rows | one figure, paid and per month at the foot |
| Usage, savings, offers | yes | price rise, "add as bill" | no: the app has no usage data and no offers, and would have to invent them |

The wave becomes a thread with knots, which is what the app is named after and what its splash draws.

## Consequences
- Contract and one query change; no migration.
- The server knows only the last payment of an item, so a weekly bill paid twice this month shows one payment (as in D-90 item 5), and months before this one are not offered.
- The seven-day list behind the Home tile is gone; the tile keeps its figure.

## Alternatives
- A `category` on every list item, filtered in the app: every page of the month would be read to show one category.
- `categoryId` as the filter: the report answers codes, and "without one" has no id.
- A fifth tab for bills: the bar was settled in ADR-0028.
- Bills on Wallet, beside member cards: a bill is not something the user holds.
