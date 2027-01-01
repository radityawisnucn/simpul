# ADR-0065: One way in, one way to save, and savings that count

Date: 2026-12-28. Status: Accepted (owner asked in chat on 2026-12-28 to go on with everything left of UX audit 002; the choices below are the implementer's, and the two calculation rules wait for the owner's line-by-line review). Changes ADR-0028 (the Add menu), ADR-0044 and ADR-0046 (More behind the Space menu, Report beside Overview), BR-39 and BR-46. Adds D-140.

## Context
Audit 002 left numbers 4 and 8 to 21 open: ways and things mixed in one Add menu, pages two taps behind the avatar, three ways to save, two kinds of sheet header, one month told on three pages, a savings share of 0% for somebody who saves, and a daily amount that counts savings as money to spend.

## Decision
1. **Add opens the form at once.** The menu of ADR-0028 goes. The pill that names the kind lists Expense, Income and Transfer, and under a line Bill and Asset, which open their own form in the same sheet. A typed line and voice are two buttons beside the note.
2. **Save is at the bottom.** Every form saves with one wide button at the foot of its sheet, which stays in sight while the form scrolls. Where money moves between places the foot first says "Review" and then becomes the swipe. The check at the top right goes; the pencil of an entry stays, since it saves nothing.
3. **One sheet header:** a round button on the left, the title in the middle. The button is a cross, or an arrow when there is a sheet to go back to (ADR-0062).
4. **The avatar opens one menu** with the Spaces and, under them, Overview, Bills, Member cards and Settings. The page More goes. A mark beside the name shows that it opens.
5. **One question per page.** Activity: where did the money go. Overview: how is this month. Report compares months and is opened from Overview only, under the name of its tile.
6. **Savings are what was set aside (BR-39).** The SAVINGS share counts the net of what moved into SAVINGS Budgets in the period: every posting on them except expenses and the reversals of expenses, never below zero. Spending from a goal is no saving and counts nowhere. NEEDS and WANTS stay spending.
7. **A Pocket for saving is not money to spend (BR-46).** Free Funds in a Pocket that holds money for a goal, and none for a NEEDS or WANTS Budget, are left out of the pool of safe to spend.
8. Smaller: the chart in Activity folds and stays folded on the device; the rows of the Budget sheet on Home open their Budget; Budgets with money come first when recording, goals apart; one way to round a share; outlines in dark mode reach 3:1; the handle of the streak sheet is 44 high; Home holds at large text; Overview has neutral tiles, and colour only in its charts.

## Consequences
- Adding a bill or an asset takes one tap more than from the old menu; recording takes one less.
- The savings share changes for everybody at once, for the current period, with no migration.

## Alternatives
- A sixth bead for More in the bar: it crowds the thumb and still hides what is behind it.
- A mark on a Pocket that says "for saving": a setting nobody would find; the goal it holds already says it.
