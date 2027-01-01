import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/app.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/platform_capabilities.dart';
import 'package:simpul/core/screen_brightness.dart';
import 'package:simpul/core/speech.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul/features/bills/data/bills_repository.dart';
import 'package:simpul/features/cards/data/cards_cache.dart';
import 'package:simpul/features/cards/data/cards_repository.dart';
import 'package:simpul/features/fx/data/fx_repository.dart';
import 'package:simpul/features/fx/presentation/fx_provider.dart';
import 'package:simpul/features/money/data/money_repository.dart';
import 'package:simpul/features/setup/presentation/card_art.dart';
import 'package:simpul/features/wealth/data/market_repository.dart';
import 'package:simpul/features/wealth/data/wealth_repository.dart';

import 'fake_bills_repository.dart';
import 'fake_cards_cache.dart';
import 'fake_cards_repository.dart';
import 'fake_market.dart';
import 'fake_money_repository.dart';
import 'fake_screen_brightness.dart';
import 'fake_speech.dart';
import 'fake_wealth_repository.dart';

/// The app without pumping it, for tests that step through the first frames.
Widget appUnderTest(
  AuthRepository repo, {
  Locale locale = const Locale('id'),
  List<Override> overrides = const [],
  MoneyRepository? money,
  CardsRepository? cards,
  CardsCache? cardsCache,
  ScreenBrightness? brightness,
  PlatformCapabilities? platform,
  WealthRepository? wealth,
  BillsRepository? bills,
  FxRepository? fx,
  List<String> art = const [],
  SpeechInput? speech,
  MarketRepository? market,
}) => ProviderScope(
  overrides: [
    // `enterText` types on the phone's keyboard; a test of the pad turns it on.
    ownNumberPadProvider.overrideWithValue(false),
    authRepositoryProvider.overrideWithValue(repo),
    // Never the real API in a widget test; an empty server by default.
    moneyRepositoryProvider.overrideWithValue(money ?? FakeMoneyRepository()),
    apiCardsRepositoryProvider.overrideWithValue(
      cards ?? FakeCardsRepository(),
    ),
    cardsCacheProvider.overrideWithValue(cardsCache ?? FakeCardsCache()),
    screenBrightnessProvider.overrideWithValue(
      brightness ?? FakeScreenBrightness(),
    ),
    if (platform != null)
      platformCapabilitiesProvider.overrideWithValue(platform),
    wealthApiRepositoryProvider.overrideWithValue(
      wealth ?? FakeWealthRepository(),
    ),
    marketRepositoryProvider.overrideWithValue(market ?? FakeMarket()),
    billsApiRepositoryProvider.overrideWithValue(
      bills ?? FakeBillsRepository(),
    ),
    // The real one only when a test says so: no network in a widget test.
    if (fx != null) fxRepositoryProvider.overrideWithValue(fx),
    // The same with and without the local art files (ADR-0029).
    cardArtProvider.overrideWith((ref) => art),
    speechProvider.overrideWithValue(speech ?? FakeSpeech()),
    ...overrides,
  ],
  child: SimpulApp(locale: locale),
);

Future<void> pumpApp(
  WidgetTester tester,
  AuthRepository repo, {
  Locale locale = const Locale('id'),
  List<Override> overrides = const [],
  MoneyRepository? money,
  CardsRepository? cards,
  CardsCache? cardsCache,
  ScreenBrightness? brightness,
  PlatformCapabilities? platform,
  WealthRepository? wealth,
  BillsRepository? bills,
  FxRepository? fx,
  List<String> art = const [],
  SpeechInput? speech,
  MarketRepository? market,
}) async {
  await tester.pumpWidget(
    appUnderTest(
      repo,
      locale: locale,
      overrides: overrides,
      money: money,
      cards: cards,
      cardsCache: cardsCache,
      brightness: brightness,
      platform: platform,
      wealth: wealth,
      bills: bills,
      fx: fx,
      art: art,
      speech: speech,
      market: market,
    ),
  );
  await tester.pumpAndSettle();
}

/// Opens a page that no tab leads to.
Future<void> openPath(WidgetTester tester, String path) async {
  ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  ).read(routerProvider).go(path);
  await tester.pumpAndSettle();
}

/// Reduce Motion: `pumpAndSettle` would else run the thread of a message to
/// its end, and the message with it.
void stillMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

Finder byId(String id) => find.bySemanticsIdentifier(id);

/// What a screen reader finds: nothing for what is built but folded away.
SemanticsFinder reachable(String id) =>
    find.semantics.byPredicate((node) => node.identifier == id);

/// [text] rendered inside the widget tagged [id].
Finder textIn(String id, String text) =>
    find.descendant(of: byId(id), matching: find.text(text));

Future<void> enter(WidgetTester tester, String id, String text) =>
    tester.enterText(
      find.descendant(of: byId(id), matching: find.byType(TextField)),
      text,
    );

/// Moves time in small frames. The splash lets one frame advance its intro by
/// a quarter of a second at most, so one big `pump` would not finish it.
Future<void> pumpFrames(
  WidgetTester tester,
  Duration total, {
  Duration step = const Duration(milliseconds: 16),
}) async {
  for (var t = Duration.zero; t < total; t += step) {
    await tester.pump(step);
  }
}
