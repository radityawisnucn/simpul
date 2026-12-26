# ADR-0048: Search beyond the note

Date: 2026-12-26. Status: Accepted (owner said yes in chat on 2026-12-26; how it works is the implementer's). Changes what `q` of `GET /journals` matches (FR-TXN-04, ADR-0044). Adds D-123.

## Context
The search on Activity read notes only. A transaction without a note could not be found, although its row shows a Wallet, a Budget and often a category.

## Decision
1. **`q` matches what the row says**: the note, or the place as it is written on the row, institution, Wallet or Pocket, then Budget, with one space between them. "jago" finds everything on Jago, "harian makan" the Budget Makan in the Pocket Harian.
2. **Categories go by code.** The server has no category names, only codes; names live in the app in two languages. The app sends in `qCategories` the codes whose name contains the text, and a journal under one of them matches too. A reversal counts under the category its original has now, as in BR-49. Without `q` it does nothing.
3. It stays one phrase, any case, no wildcards, and combines with the other filters.

## Consequences
- No migration and no index: the list already reads only the user's own journals, and places are looked up only for journals the note did not match.
- `qCategories` is optional, so an older app keeps working and finds more than before.
- A transfer is found by either side. A search for a Wallet also lists its opening balance and corrections.
- "Dana Bebas" is a name the app gives to a system envelope, so searching for it finds nothing. The Wallet filter is the way there.

## Alternatives
- Filtering loaded rows in the app: finds only what has been scrolled to.
- Category names on the server: a second copy of the translations.
- Words in any order: more to explain and to index; not asked for.
