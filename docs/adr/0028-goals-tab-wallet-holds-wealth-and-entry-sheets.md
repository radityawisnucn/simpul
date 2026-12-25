# ADR-0028: Targets are the fourth tab, Wallet shows all assets, and entry opens as sheets

Date: 2026-12-25. Status: Accepted (owner asked for each point in chat on 2026-12-25). Supersedes the fourth tab and the full-screen Add of ADR-0019 and ADR-0022; the bar's shape, colours and centred Add stay. Relates to FR-ACC-11, FR-AST-01 to 04, FR-REC-*, FR-TRX-*, BR-49. The folders of item 2 are replaced by ADR-0036.

## Context
Wallet and Wealth both answered "what do I own" and repeated the same total. Targets were mixed into the Budget list, though people look at them for another reason. Recording money left the current screen for a full page and opened a second sheet for each choice.

## Decision
1. Tabs: Home, Wallet, Add, Activity, Target (`/goals`). Bills had the fourth place for part of the day; the owner gave it to Targets, so Bills is a page opened from Home, Overview and More. `/budgets` lists the other Budgets only. `/wealth` redirects to `/wallet`, `/wealth/assets` to `/wallet/assets`.
2. Wallet shows one total (Wallets plus assets; debts are listed below it as a minus and are not in the total), the Wallet cards with only their balance, then one folder per asset class, drawn like a wallet: open, its assets stick out as cards and the pocket shows their total; one is open at first. Breakdown and net worth live on the assets page. The IDR/USD toggle stays by the total, and a rate is only named there when it is stale.
3. Bills has two views of the same month: a stack of cards, and a calendar whose selected day lists its bills. Future due dates are projected on the client from the cycle (BR-37).
4. Add opens a small menu above the button: quick add, manual add, add asset, voice. Each opens a bottom sheet over the current tab. The routes stay, so links and tests keep working. Wallet, Pocket, Budget and category are picked inside the sheet; the picker takes the place of the keypad.
5. Activity: filters live in one menu, active ones show as removable chips, and a donut shows the month's spending per category from `GET /reports/categories` (BR-49). This brings back the category half of FR-RPT-03, cut by D-66.
6. Targets have three views, picked from a pill beside the title and kept on the device: a stack of full-width colour bands with one open at a time; a ring of cards, turned by a drag or a tap, where the front one is live; and a wheel, a turning list whose middle row shows its figure and a hundred dots, one per percent. The reference's fourth view, slanted bands, is left out (owner). All three share one slider: dragging the coin picks an amount and the button under it saves, so a slip of the thumb records nothing.
7. A new Target and a new Wallet open as sheets. The calendar opens inside the sheet, not as a dialog over it. Setting money aside with a new Target is optional: the server makes the Budget and no journal.
8. A choice from a list drops down where it is made: the active card on Home, the bank and currency of a new Wallet, and the edits of a Budget or Target, which were a row of buttons.
9. Amounts show their currency and group thousands while typed (`3.250.000`; `1.234,56` for USD). Only IDR and USD exist: a third currency needs rates, a contract change and its own ADR.
10. The Activity tab is drawn as a list. Two opposite arrows mean a transfer and nothing else.
11. Amethyst is a fill, not a text colour: links, text buttons and operators use the normal text colour.

## Consequences
- One place for assets. Net worth is one tap further away.
- Screens used as a route and as a sheet share one shell (`SimpulPage`), so their Semantics ids are unchanged.

## Alternatives
- Keep Wealth and add Targets as a sixth place: the bar is drawn for five.
- A separate sheet per choice, as before: three stacked surfaces for one expense.
