# ADR-0040: Selling an asset into a Wallet

Date: 2026-12-26. Status: Accepted (owner asked for it in chat on 2026-12-26; the rules are the implementer's, and the ledger and migration parts wait for the owner's line-by-line review). Extends ADR-0039 item 4. Adds D-112.

## Context
A swap moves units between holdings. Turning a holding into money took two unrelated steps: lower the quantity, then adjust the Wallet, which could end half done and called the money a correction.

## Decision
1. `POST /assets/{id}/sell` takes units off an asset and posts what was received to one account, in one transaction (BR-52). It needs an `Idempotency-Key`, like every endpoint that writes a journal, and the asset's `version`.
2. The journal has its own type, `ASSET_SALE`: one positive posting on Free Funds, or on a tracking account. It is not income. Net worth stays the same but for the price got, and counting the proceeds as income would inflate every report and the safe amount per day.
3. The amount is what the user received, in the account's currency. The app proposes the market value, converted at the reference rate when the currencies differ, and the user can change it: fees and spread are real. The server stores no rate.
4. The note starts as the units and the asset ("0.002 BTC"), so the history reads without the asset.
5. A sale cannot be voided or edited: the mirror would take the money back and leave the units gone. A mistake is put right on the asset and with "adjust balance".
6. Selling everything archives the asset. Deposits and debts have no units and cannot be sold.
7. The ledger writes the journal through `EntryTx`; the asset row is locked after the account (ADR-0006), as a bill is when it is settled.

## Consequences
- Migration 00015 adds the type to the check on `journal_entries.type`. Rolling back keeps existing sales and refuses new ones.
- The realised gain is not kept. The asset shows only what is unrealised.
- Buying from a Wallet is not built; it would be the mirror, `ASSET_PURCHASE`.

## Alternatives
- `INCOME`: no migration, but a sale of ten million would read as pay.
- `ADJUSTMENT`: no migration, but it means "the balance was wrong", which it was not.
