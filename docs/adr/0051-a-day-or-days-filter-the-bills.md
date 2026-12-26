# ADR-0051: Days picked on the calendar filter the bills, and paid is said in words

Date: 2026-12-26. Status: Accepted (owner's feedback in chat on 2026-12-26; what was left open is the implementer's). Replaces ADR-0046 item 2 and the tick of its item 1. Adds D-126.

## Context
A tap on a day opened the detail of its bill, or a floating list when there were several. The owner wants the calendar to choose and the list to answer, for one day or for a span of days. The tick on a paid bill was also read as "somebody ticked this" by someone who had not marked anything: the sample data of a demo settles the bills of the month up to today, so those bills are paid, but a tick does not say so.

## Decision
1. **A tap on a day picks it.** Below the calendar only what falls on it stays, as rows or cards, under the date. Nothing opens from the calendar; a tap on a row or a card opens the detail.
2. **A drag picks a span**: sideways from the first day, or in any direction after holding it briefly. A drag up or down that was not held scrolls the page, as anywhere else.
3. **Back to all**: a second tap on the same day, or the cross beside the date. Another month or the year view also drops the choice.
4. **Any day can be picked.** One without a bill says so, or a tap on it would look broken.
5. **For a screen reader and a keyboard** every day is a button that says its bills and whether it is picked. For a screen reader a second day ends the span, as in the calendars of the forms; on a keyboard that is Shift with Enter or Space.
6. The list keeps the height it had, so filtering does not move the calendar under the finger.
7. **Paid is pale and says "Paid 5 Dec"**, in the row and to a screen reader. No tick on any bill.

## Consequences
- App only. The floating list of a day and its strings go.
- "+2" on a crowded day stays.
- The sum beside the date is of the expenses in it, and only when there is more than one and they share a currency.

## Alternatives
- Two taps for a span, as in the forms: a tap on another day has to move the choice here, which is the more common wish.
- A small tick as a badge: still a tick.
