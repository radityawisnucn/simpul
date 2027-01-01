# ADR-0059: A Wallet is picked from a panel in the sheet

Date: 2026-12-26. Status: Accepted (owner asked for it in chat on 2026-12-26 with two pictures: a Wallet is chosen inside the sheet, not from a dropdown, except on Home; grouping and order are the implementer's). Changes ADR-0050 (item 10, the Wallet row of the bill form). Adds D-134.

## Decision
1. **The choices open in the page or sheet itself**, right under what was tapped, and push the rest down. A second tap closes them.
2. **Each Wallet is its card in small, its name, and its balance under it**, in groups by kind (bank, e-wallet, cash). With one kind there is no heading. The one picked has a tick.
3. **Where**: recording, transfers, selling an asset, changing a transaction, bills, goals and allocating. The filter on Activity stays a sheet of its own; it leads nowhere else.
4. **Home keeps its card picker**, as asked.
5. The cycle of a bill and the category of a member card stay short menus: they are words, not cards.

## Consequences
- One panel, `PickPanel`, and one form row, `WalletField`. The sheet of Allocate goes.
- In a long form the panel scrolls itself into view.
