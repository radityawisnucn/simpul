import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/app.dart';
import 'package:simpul/core/platform_capabilities.dart';
import 'package:simpul/core/screen_brightness.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul/features/bills/data/bills_repository.dart';
import 'package:simpul/features/cards/data/cards_cache.dart';
import 'package:simpul/features/cards/data/cards_repository.dart';
import 'package:simpul/features/fx/data/fx_repository.dart';
import 'package:simpul/features/fx/presentation/fx_provider.dart';
import 'package:simpul/features/money/data/money_repository.dart';
import 'package:simpul/features/wealth/data/wealth_repository.dart';

import 'fake_bills_repository.dart';
import 'fake_cards_cache.dart';
import 'fake_cards_repository.dart';
import 'fake_money_repository.dart';
import 'fake_screen_brightness.dart';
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
}) => ProviderScope(
  overrides: [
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
    billsApiRepositoryProvider.overrideWithValue(
      bills ?? FakeBillsRepository(),
    ),
    // The real one only when a test says so: no network in a widget test.
    if (fx != null) fxRepositoryProvider.overrideWithValue(fx),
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
    ),
  );
  await tester.pumpAndSettle();
}

Finder byId(String id) => find.bySemanticsIdentifier(id);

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
