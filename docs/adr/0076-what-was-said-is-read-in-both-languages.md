# ADR-0076: What was said is read in both languages

Date: 2026-12-31. Status: Accepted (owner's request in chat on 2026-12-31; the mechanics are the implementer's). Changes ADR-0031 and ADR-0071. Adds D-151.

## Context
People here mix Indonesian and English in one sentence. The recognisers of the phones take one language, and the app gave them its own: with the app in English, "lewat GoPay masuk ke transport" came out as English words.

## Decision
1. **Indonesian first for whoever keeps rupiah**, also with the app in English; English second. The Indonesian recogniser knows English shop names, the English one knows no Indonesian.
2. **iOS reads the same sound twice**, one language after the other, since two tasks at once are not dependable. The copy of the sound is in memory only, 55 seconds at most, and goes when the second reading is done. That one is dropped after 2.5 seconds.
3. **The parser picks the reading** in which most becomes a field; the recogniser's own order decides a tie.
4. **The recogniser is told the names to expect**: Wallets, Budgets and common shops.
5. **Android 14 and later may change language within a sentence**; five readings come back. The web has one language, the first.

## Consequences
- Up to 2.5 seconds between the last word and the final line on iOS. The first reading fills the form meanwhile.
- The names of Wallets and Budgets go to the phone's recogniser, which may be a server of Apple or Google where the phone cannot do it alone. The sound already did.
- Not tried with a voice on a phone yet.

## Alternatives
- Asking for the language each time: a question before every entry.
- A speech service that knows both: a cost, and sound leaving the phone.
