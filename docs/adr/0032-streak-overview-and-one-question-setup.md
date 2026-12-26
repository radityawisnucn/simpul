# ADR-0032: A recording streak, an Overview page, and setup that asks one thing per screen

Date: 2026-12-25. Status: Accepted (owner asked for the three in chat on 2026-12-25, with references); the counting rule BR-50 is proposed by the implementing agent, owner review pending. Brings back FR-BUD-06, cut by D-66, in another form. Changes the look of ADR-0022 for setup and Welcome only. Changed in part by ADR-0034: the pill buttons are gone.

## Context
The mockup's setup showed a form with a progress ring on each step. Reports sat behind More and answered one question per card. Nothing in the app rewarded the habit it depends on, which is entering money the day it moves.

## Decision
1. Streak (`/streak`, flame chip on Home). It counts days on which the user entered something, by the local date of entry (BR-50). Editing an old entry is not a new one and does not count (owner). It is not the older BR-38 streak over closed budget periods, which stays unbuilt. The server counts, because the phone only holds one page of history.
2. The streak animation plays once per opening: a bead runs along a thread, the thread ties into Simpul's knot, the count rises, the week fills. The drawing is our own; only the order of events comes from the reference. Reduce motion shows the end state.
3. Overview (`/overview`, from Home and More) is one screen of tiles that each answer one question and open the page behind them: Budget left, spending against last month, largest categories, money flow, Targets, Bills, net worth, streak. A tile with nothing to say is not drawn. It adds no endpoint: the figures come from the reports that exist.
4. Setup asks one thing per screen: a centred title, large pills that turn dark when picked and open their detail inside, and one dark button. The step number is read out by screen readers and not drawn. Welcome uses the same button. Base currency is a small switch in the corner of the payday step, since almost everyone keeps the default.
5. The empty Wallet step offers BCA, Mandiri, GoPay and cash directly; the full list is one tap further.

Registration and log in are sheets over Welcome, like the demo's notice: Welcome stays in sight, and closing the sheet is the way back.

## Consequences
- A day spent only filling Budgets does not count, and neither does setup, so a new user starts at 0.
- Voiding an entry later keeps the day. Someone can keep a streak with a made-up entry; there is no prize, so that is left alone.
- Overview waits for several reports; a tile appears when its own data has arrived.

## Alternatives
- Counting by `occurred_at`: backfilling a month in one evening would make a 30-day streak.
- Storing the streak on the user: a second number to keep right, for a query over one index.
- Configurable tiles: nobody asked, and the empty ones already leave.
