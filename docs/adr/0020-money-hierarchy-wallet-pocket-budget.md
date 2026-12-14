# ADR-0020: Money hierarchy Total aset > Wallet > Pocket > Budget

Date: 2026-12-10. Status: Accepted 2026-12-10 (owner, at the start of TKT-08; schema refinements and open points are recorded in D-69). Supersedes the "Wallet" term of ADR-0019 (Wallet was the envelope there). The owner still reviews the schema and ledger lines in the TKT-08 and TKT-10 pull requests.

## Context
ADR-0019 renamed the envelope (Amplop) to Wallet. The owner then described the money hierarchy as **Total aset (all wallets) > Wallet > Pocket > Budget**, asked the Wallet screens to use card designs, and asked onboarding to follow that order. In that reading a Wallet is where money sits (what the spec calls an account, Rekening), a Pocket is a part of a Wallet (Jago's "Kantong", a bank sub-pocket), and a Budget is a purpose for money (the envelope). Monveo and Worthful both call the card-shaped money containers "wallet" or "cards"; neither ties budgets to a container. Simpul does, through the cell (ADR-0004).

Today the spec models a bank sub-pocket as a separate, unrelated account, so the app cannot show a Pocket inside its Wallet.

## Decision

### Terms (UI = code)
| Level | UI | Code | Note |
| --- | --- | --- | --- |
| 1 | Total aset | sum of accounts | shown on Home; net worth adds assets and debts |
| 2 | Wallet | `account` with no parent | bank, e-wallet, cash; card design |
| 3 | Pocket | `account` with a parent | optional; a Wallet without pockets is its own single pocket |
| 4 | Budget | `envelope` | Makan, Sewa, Dana Darurat; target and deadline stay on the envelope |
| - | Dana Bebas | Free Funds | money in a pocket not assigned to any Budget |

"Rekening" stays only as the Indonesian synonym in the glossary. The Wallet tab lists Wallets as cards; Home's "Budget per kategori" lists Budgets.

### Data (proposed, owner review)
- `accounts.parent_account_id uuid NULL REFERENCES accounts(id)`, one level only (a pocket cannot have pockets), same user, same currency and same `is_budgeted` as its parent.
- A Wallet that has pockets holds no postings; its balance is the sum of its pockets. Postings, cells and Free Funds live on leaf accounts (pockets, or Wallets without pockets). The invariant "account balance = sum of its cells" holds for every leaf.
- Turning a single Wallet into one with pockets moves its balance into a first pocket ("Utama") with one TRANSFER-like journal, so history stays append-only.
- No change to envelopes or cells: a Budget is still user-level and gets money per pocket through cells.

### Onboarding order (replaces ADR-0018 steps 3 and 4)
1. Language and currency. 2. Payday. 3. **Add a Wallet** (type, institution monogram, name, balance, card design). 4. **Pockets** (optional: split the balance, or skip). 5. **Budgets per pocket** (Limit, Bill, Saving, each with its deadline, ADR-0018). 6. Review shown as the tree Total aset > Wallet > Pocket > Budget, then save. Add another Wallet loops to step 3.

## Consequences
- Spec glossary and UI wording change now; `docs/spec/08` and the ledger rules change only when this ADR is Accepted.
- ADR-0018's rule R2 (no over-allocation in the wizard) now applies per pocket.
- Credit cards (v1.1) will be Wallets too; their pockets are not allowed.
- Risk: "Wallet" for an account also names Monveo's and Worthful's card stacks, which helps; but the member-card feature ("Dompet kartu") must not use "wallet" (rename to "Kartu member").

## Addendum: type scale on 4 px
Font sizes and line heights are multiples of 4: 12/16, 16/24, 20/28, 24/32, 28/36, 32/40, 40/48. Mockups mapped 11 and 13 to 12, 14 and 15 to 16, 18 to 20, 30 to 32. Text styles `Simpul/...` in FigCraft carry the new values.
