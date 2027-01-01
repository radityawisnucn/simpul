# ADR-0047: Hide amounts

Date: 2026-12-26. Status: Accepted (owner said yes in chat on 2026-12-26; how it works is the implementer's). Adds D-121 and FR-SEC-03.

## Context
The app is opened at a till or beside someone else, and every page shows what the user owns. Amounts are written in about a hundred places, all through `formatMoney`.

## Decision
1. **One switch for the whole app**: an eye beside the total on Home, and a row in Settings. It is kept on the device, not on the account.
2. **Hidden, an amount reads `Rp ••••`**, always four dots, so its length says nothing. The sign and the currency stay. Units of an asset are hidden too, because units times a public price is the amount.
3. **What the user is typing stays readable**, with the total it makes and the message that confirms it: a figure that cannot be checked is worse than one that is seen. That covers the forms for transactions, transfers, allocation, bills, goals and assets, and all of setup. Balances shown beside them are hidden.
4. Percentages, charts, bars and exchange rates stay.
5. `formatMoney` reads one flag and `exactMoney` ignores it. When the switch changes, the app rebuilds every widget once, instead of a hundred call sites watching a provider.

## Consequences
- A new place that shows money is covered by calling `formatMoney`; a new form has to choose `exactMoney` for what is typed.
- App only. CSV export and what the server returns are unchanged.
- It is cover from a glance, not protection: anyone holding the unlocked phone can switch it off. App lock stays cut (D-66).

## Alternatives
- Blurring: the length and the first digits of a large figure still show.
- A provider watched at each call site: a missed one would leak an amount without any test noticing.
