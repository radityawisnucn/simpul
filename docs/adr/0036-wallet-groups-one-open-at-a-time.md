# ADR-0036: Wallet is a list of groups with one open at a time

Date: 2026-12-25. Status: Accepted (owner asked for it in chat on 2026-12-25 and left bank with e-wallet to the implementer). Replaces the asset folders of ADR-0028 item 2. Adds D-108.

## Context
The Wallet cards always lay open above the asset folders, and an open folder kept its dark pocket around thin strips. With many Wallets and assets the page grew long, and assets did not look like the cards above them.

## Decision
1. Groups: money in Wallets first (banks, e-wallets and cash together), then one per asset class, debts last. Banks and e-wallets share a group because both are money to pay with; the filter tells them apart.
2. A closed group is a dark pocket with its total. Opening one takes the pocket away: its cards lie on the page, drawn like Wallet cards, with a wider gap to the groups below. Opening one closes the other. The money group is open at first.
3. Six cards show; the rest wait behind a button.
4. The money group filters by bank, e-wallet and cash, offering only the kinds the user has, and sorts by the user's order, value or name. Asset groups sort by value or name. The choice lasts while the page does.
5. An asset card carries its symbol and value in the colour of its class, without a chip.

## Consequences
- Amounts in another currency sort after those in the base currency: comparing them needs a rate the list does not have.
- Budgets and Targets, such as an emergency fund, are not groups here: they are what the money is for, not where it is (ADR-0020).

## Alternatives
- Bank and e-wallet as two groups: most people have few e-wallets, so it would be one more tap for a card or two.
- Several groups open at once: the page grows long again.
