# TKT-21 Member Cards, Mobile Side Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use subagent-driven-development (recommended) or executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The cards screens (S60 to S62, built from FigCraft in PR #24 on in-memory data) read and write the real `/cards` API, render the code locally, keep an offline copy, and raise the brightness on the detail screen.

**Architecture:** Same layering as accounts and Budgets: `CardsRepository` (API, plus an in-memory one for the demo sample and for users the server does not hold yet) under an `AsyncNotifier` controller; screens map `DioException` through `problemCode` and `fieldErrors`. Offline copy goes through a `CardsCache` interface; the Android build gets an implementation on `flutter_secure_storage` (already a dependency), the PWA gets none until its ADR. Brightness goes through a `ScreenBrightness` interface behind `PlatformCapabilities.canSetBrightness`, with a small native channel on Android.

**Tech Stack:** Flutter, Riverpod 3, go_router, dio via `simpul_api` (`CardsApi`, `MemberCard`, already generated), gen-l10n.

**Spec:** FR-CRD-01 to 05 (`docs/spec/02-requirements.md`), BR-40 and BR-41 (`docs/spec/10-business-rules-and-calculations.md`), `docs/spec/09-api-contract.md` (cards), D-83 (`docs/spec/18-decision-log-assumptions-backlog.md`), TKT-21 row in `docs/spec/16-delivery-plan-tickets-risks.md`. Pattern: `docs/superpowers/plans/2026-12-15-connect-mobile-to-api.md`.

## Global Constraints

- No new dependency without an ADR: no QR encoder, no `drift`, no `screen_brightness`, no IndexedDB wrapper. ADR drafts (Proposed) cover QR and the offline store.
- Card number is secret: never logged, never in an error text, never in plain storage. `flutter_secure_storage` on Android only; on the web build nothing is persisted.
- `kIsWeb` only inside `core/platform_capabilities.dart`; UI asks `PlatformCapabilities`.
- Every interactive widget has `Semantics(identifier: SemanticsIds.x)` as `screen.element.kind`; no hard-coded UI strings (`app_id.arb` and `app_en.arb`, then `flutter gen-l10n`).
- Edit a card on its own page, never a popup; confirm before delete; icons carry labels; error text to the right of the field on web and below on mobile (the app is mobile: below).
- Card face text needs 4.5:1 against the face colour (CLAUDE.md of the user, WCAG AA).
- Limits: 50 cards, 25 for a demo user (409 `LIMIT_REACHED`, BR-41). Name 1 to 60, note up to 140, number 1 to 64 after trim (BR-40).
- A demo user on sample data calls no domain endpoint (D-75): cards stay in memory there. A real user starts empty.

## Review Focus

1. Offline start with a cached list: list shows, a banner says it is a saved copy, writes fail with a message and keep the list.
2. 409 `LIMIT_REACHED` on create, 400 `VALIDATION_FAILED` per field, 404 `NOT_FOUND` on a card another device deleted: each shows a message and a way out.
3. Signing out or switching user shows nothing of the previous user's cards and wipes the stored copy.
4. A card from another client with `codeFormat` QR (no encoder yet) or a colour outside the palette opens without a crash and stays readable.
5. Moving a card re-numbers `sortOrder` only where it changes; a failed second PATCH reloads the list from the server.

## Tasks

### Task 1: Domain, mapping and validation

**Files:** Modify `lib/features/cards/domain/member_card.dart`; Test `test/cards/member_card_test.dart`.

**Produces:** `enum CodeFormat { qr, code128, ean13, code39 }`; `MemberCard{id, name, note, number, format, color (Color), favorite, sortOrder}` with `lastFour`, `displayNumber`; `memberCardOf(simpul_api.MemberCard)`; `validateCardName` (60), `validateCardNote` (140), `validateCardNumber` (BR-40, QR like CODE128); `cardPalette` (8 hex colours the form offers); `colorOfHex(String)`; `cardInk(Color)` (white or dark, whichever has the higher contrast).

- [ ] Tests: name 60 ok, 61 `tooLong`; note 140 ok, 141 `tooLong`; QR accepts printable ASCII; every palette colour reaches 4.5:1 with `cardInk`; hex `#14160F` parses; a malformed hex falls back to the first palette colour.
- [ ] Implement, run `flutter test test/cards/member_card_test.dart`.

### Task 2: Repository, in-memory repository, controller

**Files:** Create `lib/features/cards/data/cards_repository.dart`, `lib/features/cards/data/cards_cache.dart`, `test/support/fake_cards_repository.dart`, `test/support/fake_cards_cache.dart`; Modify `lib/features/cards/presentation/cards_controller.dart`; Test `test/cards/cards_controller_test.dart`, `test/cards/cards_repository_test.dart`.

**Produces:**
```dart
abstract interface class CardsRepository {
  Future<List<MemberCard>> list();
  Future<MemberCard> create({required String name, required String number, required CodeFormat format, required Color color, String? note});
  Future<MemberCard> update(String id, {String? name, String? number, CodeFormat? format, Color? color, String? note, bool? favorite, int? sortOrder}); // note "" clears
  Future<void> delete(String id);
}
abstract interface class CardsCache { Future<List<MemberCard>?> read(String userId); Future<void> write(String userId, List<MemberCard> cards); Future<void> clear(); }
class CardsState { final List<MemberCard> cards; final bool offline; }
```
`cardsProvider` is an `AsyncNotifierProvider<CardsController, CardsState>`; methods `create`, `update`, `toggleFavorite`, `move(id, -1|1)`, `remove`, `refresh`.

- [ ] Tests (fake repo and cache): load writes cache; load failure with cache gives `offline: true`; load failure without cache is an error and `refresh` retries; create adds below favourites; toggleFavorite sorts favourites first; `move` PATCHes only changed `sortOrder`s and reloads when one fails; remove drops; sample mode never calls the API repo; the user change rebuilds empty; `CardsCache.clear` runs on logout.
- [ ] Implement `ApiCardsRepository` (maps `CardsApi`), `InMemoryCardsRepository` (sample and empty), `SecureCardsCache` (`flutter_secure_storage`, JSON under `cards_cache_<userId>`; web: `NoCardsCache`), the providers (`apiCardsRepositoryProvider` is the test override point).

### Task 3: Screens

**Files:** Modify `cards_screen.dart`, `card_detail_screen.dart`, `card_form_screen.dart`, `card_face.dart`, `lib/app/router.dart` (`/cards/:id/edit`, detail redirect off the async list), `lib/core/semantics_ids.dart`, both `.arb`; Test `test/cards/cards_screens_test.dart`, `test/support/pump_app.dart` (default fake overrides).

- [ ] Tests: loading spinner; error state with retry; offline banner; empty state; create success; `VALIDATION_FAILED` field errors under the right field; `LIMIT_REACHED` message; edit on its own page prefilled; delete asks first and calls the API; QR card shows number and a notice, no crash; face text contrast; double tap on Save sends once.
- [ ] Implement; the design-pattern tiles leave the form (the API has no field for them; the face pattern comes from the card id), QR is not offered in the form (no encoder), `EAN13` message says 13 digits.

### Task 4: Brightness (FR-CRD-04)

**Files:** Create `lib/core/screen_brightness.dart`, native channel in `android/app/src/main/kotlin/id/simpul/simpul/MainActivity.kt`; Modify `card_detail_screen.dart`; Test `test/screen_brightness_test.dart`.

- [ ] Tests: on a platform with `canSetBrightness` the detail screen asks for maximum on open and restores on leave (also on dispose); without it, the hint text shows and the interface is never called; channel calls use method names `setMax` and `restore`.
- [ ] Implement; `flutter build apk --debug` compiles the Kotlin.

### Task 5: ADR drafts, docs, audit

- [ ] `docs/adr/0024-qr-encoder-for-member-cards.md` and `docs/adr/0025-offline-card-cache-storage.md` (Status: Proposed), README rows, `docs/HANDOFF.md`, spec 16 row note.
- [ ] `flutter gen-l10n && flutter analyze && flutter test`; `flutter build apk --debug`.
- [ ] `3-code-audit:mp-code-review` and `antislop-code` on `origin/tkt-21-member-cards..HEAD` (the local `tkt-21-member-cards`), fix real findings.
