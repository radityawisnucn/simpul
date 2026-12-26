# ADR-0041: A goal in parts, goals as tickets, and quick add by voice

Date: 2026-12-26. Status: Accepted (owner asked for it in chat on 2026-12-26, with a picture; the rules are the implementer's, and the migration waits for the owner's line-by-line review). Changes ADR-0028 (the ring view) and extends ADR-0031 (voice). Adds D-113 and D-114 (item 8, asked for in chat the same day).

## Context
"Liburan Bali, Rp 8.000.000" says what to save but not what for. The owner wants to split a goal (outbound ticket, return ticket, lodging, food), so that saving doubles as the budget of the trip, wants to share it, and wants to make a goal by saying it. The line "3 target, Rp 10.500.000 tersimpan" above the goals goes.

## Decision
1. A goal has up to 20 parts, each a name and an amount, in order (BR-53). They are a plan: no part holds money, no posting names one, and the ledger does not change.
2. What is saved fills the parts from the first to the last. The client computes it, as it does the progress of the goal.
3. The parts together never exceed the target. What is left over shows as "not split yet". In the app, saving parts that add up to more raises the target in the same request.
4. They are stored on the envelope as `target_parts jsonb`, so they share its version and are replaced as a whole. Removing the target, or leaving SAVINGS, removes them.
5. The Target tab opens on tickets: one card per goal, dragged sideways or moved with the arrows, with its parts listed below. The bars at the foot of a ticket are its progress. Tickets take the place of the ring, which was the same idea; the stack and the list stay.
6. Sharing sends a picture of the ticket and its parts through the system share sheet. Amounts are hidden until the user turns them on: the picture leaves the app. There is no link and no shared account.
7. The new goal form starts with one line to type or say: "Liburan Bali: tiket 2 juta, hotel 3 juta, Juni 2027". The device's recogniser turns speech into text (ADR-0031), a parser in the app fills the form, and the user saves it. Nothing is created from speech alone.
8. A part can be marked as paid. It then counts as covered in full and takes nothing from the savings, which go to the parts still open. The goal has reached what is saved plus what is paid. The mark moves no money: the app offers to record the expense, already filled in, because money that left the goal must also leave its balance.

## Consequences
- Migration 00016 adds one column with a default; existing goals have no parts.
- Marking a part as paid without recording the expense, when the money came from the goal, counts that money twice. Only the user knows where it came from, so the app asks instead of posting by itself.
- Money spent from a goal without marking a part lowers its progress, as before.
- The parser knows months, "6 bulan lagi" and amounts in figures. Amounts in words ("lima juta") are not read; recognisers write figures.

## Alternatives
- One envelope per part: real money per part, but four Budgets per trip against a limit of 30, and a parent to invent.
- A `goal_parts` table: ids and ordering for rows nothing refers to.
- A language model for the line: a new dependency, a cost, and the text would leave the device.
