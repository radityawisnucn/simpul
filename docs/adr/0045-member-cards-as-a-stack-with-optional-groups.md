# ADR-0045: Member cards as a stack, with groups if wanted

Date: 2026-12-26. Status: Accepted (owner's feedback in chat on 2026-12-26; the list of categories is the implementer's, and the migration waits for the owner's review). Replaces ADR-0044 item 3 as far as the deck goes. Adds D-119.

## Context
ADR-0044 drew the member cards as tickets, like the goals. The owner does not want them to look the same: a plain stack of cards, no arrows or dots. Grouping by category should be a choice, and a group is only a line of text, as in Worthful, not a dark card as on Wallet.

## Decision
1. The view "Member cards" on Wallet shows one stack, the front card whole. A tap opens the card with its code, as before.
2. A small menu above switches between "One stack" (the default) and "By category". The choice is kept on the device.
3. By category, each group is its name in text with a stack under it. Groups without a card are not shown.
4. A card has a category: `SHOPPING`, `FOOD`, `SPORT`, `FUN`, `TRAVEL` or `OTHER`, picked in the card's form. Cards made before have `OTHER`.
5. Adding is a dashed card below the stack.

## Consequences
- Migration 00017 adds `member_cards.category` with a default. `category` is optional when a card is created or changed.
- The list is fixed, so names can be translated and groups keep an order. A name of the user's own is not possible.
- The ticket deck stays with the goals alone.
