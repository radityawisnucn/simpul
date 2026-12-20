# TKT-20 Wealth, mobile side: implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use executing-plans (inline) to implement this plan task by task. Steps use checkbox syntax.

**Goal:** The Wealth screens (S50, S55, S56) read and write through the TKT-20 API instead of in-memory lists.

**Architecture:** Same layers as `features/money`: a `WealthRepository` interface (API implementation over the generated `WealthApi`, plus an in-memory sample implementation for a demo on sample data, D-75), Riverpod providers in `wealth_controller.dart`, a fake repository for widget tests. Server figures (value, cost, PnL, PnL %, converted summary) are shown as the server sends them; the client computes a value only for the form preview and the sample repository, with `BigInt` decimals (no `double`).

**Tech stack:** Flutter, Riverpod 3, go_router, `simpul_api` (generated), gen-l10n.

**Spec:** FR-WLT-01..06, FR-FX-03, FR-FX-04, BR-30, BR-32, BR-41, SCR-M24..M26 (`docs/spec/02`, `05`, `10`), API contract `/assets`, `/wealth/summary`, decision D-80, `docs/superpowers/plans/2026-12-18-tkt-20-wealth.md` (backend).

## Global constraints

- Money is int64 minor units. Quantity and prices are decimal strings on the wire; no `double`, no `num` in `features/wealth/domain` (an existing test greps for it).
- Stocks: API quantity is shares; the UI types and shows lots = shares / 100 (string shift, no column).
- Every interactive widget has `Semantics(identifier: SemanticsIds.x)` named `screen.element.kind`. No hard-coded UI strings (`app_id.arb` and `app_en.arb`, then `flutter gen-l10n`). No `kIsWeb`. UI terms equal code terms.
- A demo user on sample data never calls the server (403 `ONBOARDING_REQUIRED`); any other onboarded user does. A new user starts empty.
- Panduan UI/UX: loading state, error message with the fix step, confirm before archive, edit on its own page, labelled icons, form errors beside/below the field, submit disabled until required fields are filled.
- Do not touch the Go side or `POST /onboarding/complete` (still rejects `assets`).

## Review focus

1. `FX_UNAVAILABLE` (503) on the summary: message, retry, and a way back to the base currency; never a blank screen.
2. `VERSION_CONFLICT` (409) on PATCH: reload the asset and say so; `ARCHIVED` and `NOT_FOUND` leave the form.
3. `LIMIT_REACHED` (409) on create: say the limit, keep the typed values.
4. A stale rate (`fx.stale`) shows a visible warning with text, not colour only.
5. Lots: `2` lot sends `200`; a stock of 250 shares shows `2,5 lot`; a deposit and a debt send no quantity.

## Tasks

### Task 1: decimal helpers (domain)

Files: create `lib/features/wealth/domain/decimal.dart`; test `test/wealth/decimal_test.dart`.
Produces:
- `String? parseDecimal(String text, {int maxFraction = 8, int maxInteger = 16})`: `"2,5"` and `"2.5"` give `"2.5"`; empty, `"abc"`, too many digits, `"1,2,3"` give null; no leading zeros or trailing zeros in the fraction.
- `String shiftDecimal(String value, int places)`: moves the point; `shiftDecimal("2", 2) == "200"`, `shiftDecimal("250", -2) == "2.5"`.
- `int valueMinor(String quantity, String price, int exponent)`: `round_half_even(q x p x 10^exponent)`; `valueMinor("200", "9700", 0) == 1940000`, `valueMinor("1.5", "10.25", 2) == 1538` (1537.5 minor units, half to even).
- `int tenths(String pct)`: `"12.8"` gives 128, `"-4.3"` gives -43.
- `String formatDecimal(String value, String locale)`: `"2.5"` gives `2,5` for `id`, trimmed.
- [ ] Write the tests, watch them fail, implement with `BigInt`, run, commit `feat(mobile): decimal helpers for wealth (TKT-20)`.

### Task 2: domain, mapper, repository

Files: rewrite `domain/asset.dart` (Asset with strings and server figures, `AssetClass { stock, crypto, fund, gold, deposit, debt }` in API order, `WealthSummary`, `WealthFxStamp`, `AssetInput`, `AssetPatch`; keep `FxRate` for the sample); create `data/wealth_repository.dart` (interface, `ApiWealthRepository`, `wealthApiRepositoryProvider`), `data/wealth_mapper.dart`; test `test/wealth/wealth_repository_test.dart`, `test/support/fake_wealth_repository.dart`.
Produces:
```dart
abstract interface class WealthRepository {
  Future<List<Asset>> list();                        // active assets, oldest first inside a class
  Future<Asset> create(AssetInput input);
  Future<Asset> update(String id, int version, AssetPatch patch);
  Future<void> archive(String id);
  Future<WealthSummary> summary(String displayCurrency);
}
```
Tests (FakeAdapter, same harness as `money_repository_test.dart`): `list` flattens the groups; `create` sends decimal strings and a null `quantity` for DEPOSIT and DEBT; `update` sends `version` and `""` to clear `symbol`, `avgBuyPrice`, `interestRatePct`, `note`; `archive` posts to `/assets/{id}/archive`; `summary` sends `displayCurrency` and maps `fx` (null stays null); a 503 `FX_UNAVAILABLE` surfaces as a `DioException` that `problemCode` reads.
- [ ] Failing tests, implement, run, commit `feat(mobile): wealth repository over the generated client (TKT-20)`.

### Task 3: sample repository and providers

Files: create `data/sample_wealth_repository.dart`; rewrite `presentation/wealth_controller.dart`; test `test/wealth/sample_wealth_repository_test.dart`.
Produces: `wealthRepositoryProvider` (sample or API), `assetsProvider` (`AsyncNotifier<List<Asset>>` with `create`, `update`, `archive`), `wealthSummaryProvider` (`FutureProvider.autoDispose.family<WealthSummary, String>`), `displayCurrencyProvider` (`Notifier<String?>`, null means base), `wealthClockProvider`.
Tests: the sample returns the three sample assets and the old figures (net worth 21.840.000, FX stamp 7 Des, 16250); USD display converts with integer rounding; create then list shows the new asset; archive removes it; a stale `version` throws a 409 `VERSION_CONFLICT`-shaped `DioException`.
- [ ] Failing tests, implement, run, commit `feat(mobile): sample wealth repository and providers (TKT-20)`.

### Task 4: screens

Files: modify `presentation/wealth_screen.dart`, `assets_screen.dart`, `asset_form_screen.dart` (create and edit), `wealth_widgets.dart`, `lib/app/router.dart` (`/wealth/assets/:id/edit`), `lib/core/semantics_ids.dart`, `app_id.arb`, `app_en.arb`; rewrite `test/wealth/wealth_screen_test.dart` and `asset_test.dart`; `appUnderTest` overrides `wealthApiRepositoryProvider` with the fake.
Behaviour: loading spinner; error with retry; `FX_UNAVAILABLE` message with "show in <base>" and retry; stale warning line with an icon; rate line "Rate <date>"; row tap opens the edit page; edit page has Archive with a confirm dialog; create form has the quote currency, maturity date and interest for deposit and debt, a note; Save disabled until name, quantity (where asked) and current price are valid; errors for `LIMIT_REACHED`, `VERSION_CONFLICT`, `VALIDATION_FAILED` and a generic failure.
- [ ] Failing widget tests per behaviour above, implement, run `flutter analyze && flutter test`, commit per screen.

### Task 5: audit and handoff

- [ ] `3-code-audit:mp-code-review` and `antislop-code` on the diff, fix real findings, update `docs/HANDOFF.md` (wealth mobile done, what is left), commit.

## Left on purpose

- Net worth on Home: Home has no slot for it; not added.
- `POST /onboarding/complete` rejecting `assets`: untouched.
- Sub-rupiah prices in IDR (IDR prices are typed as whole rupiah, like every other amount in the app); USD takes up to four decimals.
- Allocation chart: the summary carries `allocation`, the mockups have no chart; not drawn.
- No `Idempotency-Key` on asset writes (D-80 item 5): a create retried after a timeout can duplicate; nothing to replay against.
- The sample repository has no 50-asset demo limit and always carries an FX stamp.
- `AssetFormScreen.build` is long; it stays one screen until a third form needs the same validation.
