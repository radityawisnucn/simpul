import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/app.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';

Future<void> pumpApp(
  WidgetTester tester,
  AuthRepository repo, {
  Locale locale = const Locale('id'),
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repo), ...overrides],
      child: SimpulApp(locale: locale),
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
