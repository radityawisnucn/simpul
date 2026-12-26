# ADR-0042: Home tiles, interlocking Wallet cards, and a chart per account

Date: 2026-12-26. Status: Accepted (owner asked for it in chat on 2026-12-26 and pointed at the second picture of ADR-0039; what the owner left open is the implementer's). Replaces the joined cards on Home and the long filter of ADR-0039, and changes ADR-0028 (Activity).

## Context
ADR-0039 took the dark notched card for Home's Budgets and bills. The owner meant the other picture: plain square cards side by side with a dashed plus, and the transactions below. The Wallet cards should lock into each other instead of leaving holes. The filter lists every kind at once, and Activity's one menu mixes types with every account, which gets too long with many banks. Member cards sit behind More, where they are hard to find.

## Decision
1. **Home order**: net worth, a row of tiles, the period with money out and in, then the transactions of that period.
2. **Tiles** are plain cards in a row that scrolls sideways: Budgets and bills due at first, up to four in all, picked behind the dashed plus from Budgets, bills due, goals, investments and member cards. The pick is kept on the device. A tile opens a sheet with its list; goals and investments open their own page.
3. **Transactions on Home** are those of the days picked, five at most. "See all" goes to Activity.
4. **A transaction** opens as a sheet, and so does its edit form.
5. **Wallet cards interlock**: each has a tab at the bottom that fills the cut in the top of the next, down to the dashed "Add Wallet". The first has a flat top. The chevron sits in the tab. The currency sign is smaller than the figure.
6. **The filter has four entries**: Everything, Cash (bank, e-wallet, cash), Investments (the asset classes but not debts), and Custom, which opens a sheet with a box per kind. Debts are part of Everything and Custom only. Net worth on Home uses the same menu.
7. **Member cards** are a group on Wallet, last before "Add Wallet". They hold no money and are in no total. More keeps its entry. A card opens as a sheet. The demo has the five cards of the mockup S60.
8. **Activity**: the account is picked with a button under the title that opens a sheet with each account's card and balance, with the arrows beside it, or by swiping the chart. The filter menu keeps the types alone. The chart shows for every account and every type, so `GET /reports/categories` and `GET /reports/cashflow` take an `accountId` that covers a Wallet's Pockets.

## Consequences
- No migration. An account that is not the user's is 404, as in `GET /journals`.
- A chart of an account in another currency is in the base currency, converted as in BR-35.
- The group of bank, e-wallet and cash is called Cash ("Kas").

## Alternatives for the account picker
- A row of chips: quick with three accounts, a long scroll with ten.
- A menu: what was there, and what the owner found too long.
