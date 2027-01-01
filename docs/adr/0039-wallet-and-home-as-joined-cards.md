# ADR-0039: Wallet and Home as joined cards, details as sheets, asset swaps

Date: 2026-12-26. Status: Accepted (owner asked for each point in chat on 2026-12-26, with two pictures; the defaults marked "implementer" wait for review). Refines ADR-0028, ADR-0033 and ADR-0036. Adds D-111.

## Decision
1. **Joined cards.** A group is a dark card with a step cut into the middle of its top and bottom edge. Two cards under each other form one hole, and the chevron that opens the upper one sits in it. The first line says what it is, the second a share or a percentage and the amount. Open, the dark colour goes (ADR-0036 item 2) and the cards lie under it.
2. **Wallet.** The title drops down a list of what to show: bank, e-wallet, cash and each asset class held. The total follows it. The IDR/USD switch takes the place of the add button; adding a Wallet is a dashed card at the end.
3. **Details are sheets.** A Wallet, a Pocket, an asset and an asset class open over the tab. "Details" of a class opens that class only, with a ring of each holding's part. Editing is one step further, from the detail.
4. **Swaps.** `POST /assets/swap` takes from one holding and adds to another in one transaction; the UI is the transfer sheet. What arrives counts as bought at the target's current price, so its average price moves and no exchange rate is needed. Swapping everything archives the source. Deposits and debts have no units and cannot be swapped. Both versions are sent, so a repeated request is a 409 and never a second swap.
5. **Home.** The switch sits at the right edge of the net worth card. The figure drops down what counts in it. "Active card" and "Change" are gone: the card itself opens the list. The period line opens a calendar of our own with a range and shortcuts. Budgets and bills due are joined cards between the period and the transactions.
6. **One currency.** With the switch on the other currency, spending, income, Budgets and bills on Home follow, converted on the device at the reference rate the total names.
7. **Active card.** Home's Budgets are those with money in the active card; "all" shows every one.
8. **Budgets.** A Budget row has its progress as a ring around a plain icon, no bar. A new Budget needs a limit, monthly unless changed; "no limit" is no longer offered. Budgets that have none keep working.

## Consequences
- A picked range changes spending and income only. Budgets keep their own period (BR-20), which a range cannot cut.
- Selling an asset into a Wallet is not part of a swap: it would post to the ledger and needs its own decision.
- What is hidden on Wallet and in net worth is kept on the device.

## Alternatives
- Two PATCH calls for a swap: a failure between them loses a holding.
- Converting at each day's rate: exact, but four figures on one screen would each use another rate.
