# ADR-0053: The bill form fills the screen from the start

Date: 2026-12-26. Status: Accepted (owner's feedback in chat on 2026-12-26; how the empty place of the Budget is used is the implementer's). Changes ADR-0049 (item 7) and ADR-0050 (item 10) for the bill form. Adds D-128.

## Context
The form opened as tall as its fields, about three quarters of the screen, and grew when the due date dropped its calendar down: close button, fields and Save all moved. The Budget was last because an income has none, which put the calendar in the middle of the form.

## Decision
1. **Adding and editing a bill open at full height**, under the status bar, and stay so. Close and title stay at the top, Save at the bottom; only the fields between them scroll.
2. **The Budget is above the due date**, and the due date with its calendar is last. Opening the calendar scrolls it into view.
3. **An income keeps the place of the Budget** and says there where the money goes, "Goes to Dana Bebas in ...", so switching between expense and income moves nothing.

## Consequences
- `SheetPage` takes `full`. Other sheets keep the height of their content.
- With the keyboard open Save stays above it, on the smallest phones at the cost of one field in sight.

## Alternatives
- Every sheet at full height: a filter or a choice of three would be mostly empty.
- Space below the form that grows with the calendar: the close button still moves.
