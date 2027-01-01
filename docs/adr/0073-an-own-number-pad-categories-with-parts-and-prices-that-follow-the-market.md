# ADR-0073: An own number pad, categories with parts, and prices that follow the market

Date: 2026-12-30. Status: Accepted (owner's requests in chat on 2026-12-30 after trying ADR-0072 on an iPhone, with Worthful's Expense Categories, W70 to W72, W114 and W115 as the reference; the sources, the limits and the rules of recognition are the implementer's). Changes ADR-0010 (asset prices stay manual), ADR-0018 and ADR-0069 (goals in setup), ADR-0020 (Pockets in setup) and ADR-0072 (items 7 and 8). Adds D-148.

## Context
The row with `000` over the phone's number pad looked like an afterthought and failed when `000` was pressed twice in a row on the owner's phone. That could not be reproduced in a test; the likely cause is that the phone's keyboard keeps its own copy of the text and sends an older one back over what the row had written. In the Pocket step everybody had to lower the daily Pocket by hand. Budgets had 24 icons, categories no parts. Goals in setup had a form of their own. Every asset price was typed by hand, and neither assets nor bills were recognised by name.

## Decision
1. **Amounts are typed on the app's own pad**, with `000` and `+ − × ÷` among the digits, or a decimal mark where an amount has decimals. The field shows the result, the pad the sum. The phone's keyboard has no part in it, so nothing can be written back. Pages and sheets make room for the pad as for a keyboard. A desk's browser keeps its own keys.
2. **The first Pocket holds what the others leave.** Its amount is shown, not typed, and setup cannot go on while the others take more than the Wallet has.
3. **A category can have parts** (`categories.parent_id`): 21 whole EXPENSE categories, eight of them new, with 61 parts. The code of a part starts with that of its whole, `food_drinks.coffee_snacks`. Reports and the category filter count a part under its whole. They stay system rows: users do not make their own yet.
4. **A Budget takes a category, in setup and in the app**; a part gives the Budget its name and icon. Setup sends the code (`categoryCode`), since there are no ids before there is a session. There are 90 icons, the first 18 on show.
5. **Goals in setup use the form of the app** and show as its tickets. `POST /onboarding/complete` takes the date and the parts of a goal.
6. **Coins and gold can follow the market** (`assets.follows_market`). `GET /market/price` answers for 31 coins from CoinGecko and for a gram of gold from gold-api.com, both free and without a key. A price is stored once for everybody and asked again after ten minutes; a job every 15 minutes writes it to the assets that follow it. Only coin ids and `XAU` leave the server, nothing about a user. The endpoint is open, because setup has no session; it answers known symbols only and the source is asked at most once a minute.
7. **Stocks, funds, deposits and debts keep a typed price.** No free source without a key allows it: Stooq no longer answers, and Yahoo's robots.txt refuses every program.
8. **The name of an asset or a bill fills in the rest.** Lists in the app recognise coins, stocks of the US and of IDX, gold, funds, deposits and debts, and the services a bill can be for. A guess sets the type, symbol and currency, or the category, cycle, kind and Budget. Whatever was chosen by hand stays.
9. **Bills are found in the history.** The Bills page reads the expenses of the last 100 days on the phone and offers what comes back: a known subscription after one payment, a known service after two, anything else after three of about the same amount. A tap opens the form filled in; a cross waves it away on that phone.

## Consequences
- Migration 00019 adds rows to `categories` and two columns; its Down refuses while something uses a new category.
- A price that moves changes neither the version of an asset nor its history: an open form does not conflict.
- World gold is not the price of a shop here. The form says so, and the switch goes back to a typed price.
- CoinGecko's free tier is limited and must be named: the form shows the source beside the price.
- An app older than this server shows the code of a part instead of a name.
- An amount can no longer be pasted on a phone.

## Alternatives
- Keeping the phone's pad and mending the row: the race with the keyboard would stay.
- No daily Pocket at all: money that is in no Pocket has no place in the ledger once a Wallet is split (INV-9).
- Grouping categories in the app only: reports and the filter would not know about it.
- A key for a stock price service: possible later, needs an account of the owner and a limit per day.
