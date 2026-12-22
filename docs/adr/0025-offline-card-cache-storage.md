# ADR-0025: Where the offline copy of member cards lives

Date: 2026-12-18. Status: Accepted for the PWA part on 2026-12-22 (owner chose option A, IndexedDB with a non-extractable key); the Android part is built as an interim and stays open for review. Relates to FR-CRD-02, FR-CRD-06, D-07, D-45, D-83, D-84.

## Context
FR-CRD-02: the app caches the cards so they open without internet, "drift on Android, IndexedDB on PWA" (spec 12.7 repeats it). A card number is the one value in the app that is both secret and needed offline: whoever holds the number can use the loyalty account. The API returns it in plaintext to its owner (D-83), the server stores it encrypted (FR-CRD-06), and the app must never write it in plain storage or logs.

Neither `drift` nor an IndexedDB wrapper is in `pubspec.yaml`, and CLAUDE.md requires an ADR for a new dependency. Both are also wrong tools for what is cached today: at most 50 cards, about 300 bytes each, one list per user, replaced as a whole. drift (SQLite) does not encrypt, so using it for this would put numbers in a plain database file unless SQLCipher is added as well, which is another dependency and native build.

## Decision
1. The app talks to the cache only through `CardsCache` (`apps/mobile/lib/features/cards/data/cards_cache.dart`): `read(userId)`, `write(userId, cards)`, `clear()`. Any storage can be plugged in behind it.
2. Android: keep the list as one JSON entry in `flutter_secure_storage` (Keystore-backed, already a dependency, ADR-0013). Interim and built now, with no new dependency. Revisit when something larger than this list needs an offline copy (the last Home snapshot, D-45), and then decide on drift with SQLCipher or keep the secure store.
3. PWA (accepted 2026-12-22, option A): the list is one AES-GCM blob in IndexedDB (`simpul_cards`, store `kv`, entries `blob` = 12-byte IV + ciphertext and `key`). The key is a non-extractable `CryptoKey` (`crypto.subtle.generateKey`, `extractable: false`) kept in the same database, so script on the page can use it but never export it. It is a small `dart:js_interop` wrapper (`cards_cache_web.dart`, chosen by conditional import), no dependency, behind the same `CardsBlobStore` seam as Android. `flutter_secure_storage` on the web is not used: it keeps its AES key in the same `localStorage` as the data. The other two options (readable numbers at rest, no PWA offline cards) are rejected.
   - Every failure is a cache miss, never an error in the UI: no IndexedDB (private mode), no `crypto.subtle`, a missing key, a damaged blob. A write that fails keeps no copy.
   - The user id is the AES-GCM additional data on both encrypt and decrypt (and stays in the plaintext too), so a blob written for one user does not open for another even if its JSON were edited. Reading as another user therefore fails to decrypt and drops the copy (one copy at a time, and sign-out wipes it anyway).
   - Writes run one at a time in the tab, and a new key is stored only if none is there (checked and put in one transaction). If encrypt or decrypt fails, blob and key are both deleted so the next write starts clean; a second tab racing the first is healed this way on its next read.
   - Limits: the key protects the number from a copy of the storage and from script that reads storage, not from script that runs inside the page (it can ask the key to decrypt); the CSP of `web/_headers` is what holds that line. It needs no change for IndexedDB or SubtleCrypto.
   - Risk: iOS Safari may evict a site's IndexedDB after a long period of inactivity (and the PWA has no persistent-storage grant). The copy is then gone, the list reloads from the server when online, and a cache miss is not an error. Not tested on a real iOS Safari.
   - The copy helps while the app is open and the connection drops. A PWA cold-started with no network still shows the browser's offline page (ADR-0027, item 3).
4. The copy is cleared on sign-out and on account deletion, and a copy that belongs to another user is never returned (`SessionController`, `CardsCache.read(userId)`).

## Consequences
- Android users get FR-CRD-02 now, with numbers encrypted by the Keystore.
- PWA users get the offline copy from the same run of the app (see the limits in item 3).
- Spec 12.7 and FR-CRD-02 no longer say "drift"; they state what is built (secure storage on Android, IndexedDB with a non-extractable key on web).
- The `CardsCache` interface kept the option open without touching the controller or the screens; only the provider picks the store.

## Alternatives
- drift on Android and drift web on PWA, as the spec says: a heavy dependency pair, plaintext at rest by default, for a 15 KB list.
- Cache without the number (last four only): the code cannot be drawn, which defeats the feature.
- Server only: a till with no signal cannot show the card.
