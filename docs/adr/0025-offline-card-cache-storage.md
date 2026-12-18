# ADR-0025: Where the offline copy of member cards lives

Date: 2026-12-18. Status: Proposed (owner decision needed; the Android part is built as an interim). Relates to FR-CRD-02, FR-CRD-06, D-07, D-45, D-79, D-80.

## Context
FR-CRD-02: the app caches the cards so they open without internet, "drift on Android, IndexedDB on PWA" (spec 12.7 repeats it). A card number is the one value in the app that is both secret and needed offline: whoever holds the number can use the loyalty account. The API returns it in plaintext to its owner (D-79), the server stores it encrypted (FR-CRD-06), and the app must never write it in plain storage or logs.

Neither `drift` nor an IndexedDB wrapper is in `pubspec.yaml`, and CLAUDE.md requires an ADR for a new dependency. Both are also wrong tools for what is cached today: at most 50 cards, about 300 bytes each, one list per user, replaced as a whole. drift (SQLite) does not encrypt, so using it for this would put numbers in a plain database file unless SQLCipher is added as well, which is another dependency and native build.

## Decision (proposed)
1. The app talks to the cache only through `CardsCache` (`apps/mobile/lib/features/cards/data/cards_cache.dart`): `read(userId)`, `write(userId, cards)`, `clear()`. Any storage can be plugged in behind it.
2. Android: keep the list as one JSON entry in `flutter_secure_storage` (Keystore-backed, already a dependency, ADR-0013). Interim and built now, with no new dependency. Revisit when something larger than this list needs an offline copy (the last Home snapshot, D-45), and then decide on drift with SQLCipher or keep the secure store.
3. PWA: nothing is stored yet (`NoCardsCache`). `flutter_secure_storage` on the web keeps its AES key in the same `localStorage` as the data unless the app supplies a wrap key, so it would hide a number from a glance, not from anyone with the browser profile. The PWA therefore shows cards only while online until the owner picks one of:
   - IndexedDB through a small `dart:js_interop` wrapper (no dependency) holding an AES-GCM blob, with a non-extractable `CryptoKey` kept in IndexedDB itself, so the key cannot be exported from the page. Costs about 100 lines and needs a real-browser test.
   - Accept readable-at-rest numbers on the web, and say so in the privacy text (FR-SEC).
   - Give the PWA no offline cards and drop the PWA half of FR-CRD-02.
4. The copy is cleared on sign-out and on account deletion, and a copy that belongs to another user is never returned (`SessionController`, `CardsCache.read(userId)`).

## Consequences
- Android users get FR-CRD-02 now, with numbers encrypted by the Keystore.
- PWA users do not get offline cards until the owner decides item 3. The card list on the PWA shows the load error and a retry when offline.
- Spec 12.7 and FR-CRD-02 say "drift"; they stay as written until the owner decides, then are corrected in the same change as this ADR is accepted.
- The `CardsCache` interface keeps every option above open without touching the controller or the screens.

## Alternatives
- drift on Android and drift web on PWA, as the spec says: a heavy dependency pair, plaintext at rest by default, for a 15 KB list.
- Cache without the number (last four only): the code cannot be drawn, which defeats the feature.
- Server only: a till with no signal cannot show the card.
