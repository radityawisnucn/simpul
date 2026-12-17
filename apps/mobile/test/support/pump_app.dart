import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/app.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul/features/money/data/money_repository.dart';

import 'fake_money_repository.dart';

/// The app without pumping it, for tests that step through the first frames.
Widget appUnderTest(
  AuthRepository repo, {
  Locale locale = const Locale('id'),
  List<Override> overrides = const [],
  MoneyRepository? money,
}) => ProviderScope(
  overrides: [
    authRepositoryProvider.overrideWithValue(repo),
    // Never the real API in a widget test; an empty server by default.
    moneyRepositoryProvider.overrideWithValue(money ?? FakeMoneyRepository()),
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
}) async {
  await tester.pumpWidget(
    appUnderTest(repo, locale: locale, overrides: overrides, money: money),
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
