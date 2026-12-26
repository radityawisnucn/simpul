# ADR-0049: A phone's type scale, a clean top on Home, Activity by period

Date: 2026-12-26. Status: Accepted (owner's feedback in chat on 2026-12-26, some of it from a UI/UX reviewer the owner asked; what was left open is the implementer's). Replaces the type scale in the addendum of ADR-0020. Changes ADR-0042, ADR-0044 and ADR-0047 (where the eye is). Adds D-124.

## Context
On the owner's screen, a window 560 px wide, everything looked too large. Two causes: pages stop at 430 px but the tab bar grew with the window, to 1.6 times its size, up to a breakpoint of 600; and the scale jumped from 12 to 16, so nearly every row was set in 16.

## Decision
1. **Wider than 430 px, the app is a 430 px column.** The breakpoint of 600 goes. The tab bar has its own size and only shrinks.
2. **Type scale**: 28, 24, 20, 18, 15, 14 and 12, on line heights that stay multiples of 4. Rows and buttons are 15, supporting rows 14, notes 12.
3. **The IDR/USD switch is 32 high to the eye and 48 to the finger**, in the top corner of its card or page.
4. **The top of Home is the total.** The eye stands beside the figure, there and on Wallet. The line with Dana Bebas and the safe amount per day goes, and so does "Alokasikan"; a shortage of Dana Bebas still shows, because it asks for something. Both figures are a tile on Overview, which opens the split.
5. **Activity: what went out and what came in are one switch** above the chart instead of three cards. A tap makes the chart and the list about that one, a second tap about everything. The daily average stands under the total in the ring.
6. **A third filter is the period**: this month, 7, 14 or 30 days, 3 months, or picked dates. It narrows the chart, the figures, the list, the search and what opens behind a category. Without one the chart is this month and the list the whole history, as before.
7. **A sheet never gets shorter while it is open.** In the bill form the Budget comes last, so switching to income, which has none, moves nothing.

## Consequences
- App only. The endpoints already took `from` and `to`.
- The text styles `Simpul/...` in FigCraft still carry the old sizes.
- Q2 A of 2026-12-08 (Home leads with Dana Bebas and safe to spend) no longer holds; the tour and FR-BUD-07 keep the figure, on Overview.

## Alternatives
- Scaling the whole page with the window: the same app in three sizes.
- A sheet at full height: still, but mostly empty for short forms.
