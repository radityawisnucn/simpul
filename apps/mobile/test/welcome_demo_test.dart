import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/app.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul/features/money/data/money_repository.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_money_repository.dart';

Future<void> _pump(WidgetTester tester, AuthRepository repo) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        moneyRepositoryProvider.overrideWithValue(FakeMoneyRepository()),
      ],
      child: const SimpulApp(locale: Locale('id')),
    ),
  );
  await tester.pumpAndSettle();
}

/// The test surface is short and wide, so the button can start below the fold.
Future<void> _tapDemo(WidgetTester tester) async {
  final button = find.bySemanticsIdentifier(SemanticsIds.welcomeTryDemoButton);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('welcome demo signs in and lands on home', (tester) async {
    await _pump(tester, FakeAuthRepository(() async => fakeSession()));

    await _tapDemo(tester);

    final greeting = find.bySemanticsIdentifier(SemanticsIds.homeGreetingText);
    expect(
      find.descendant(of: greeting, matching: find.text('Halo, Demo')),
      findsOneWidget,
    );
  });

  testWidgets('demo button shows error when API fails', (tester) async {
    await _pump(
      tester,
      FakeAuthRepository(
        () async => throw DioException.connectionError(
          requestOptions: RequestOptions(path: '/auth/demo'),
          reason: 'refused',
        ),
      ),
    );

    await _tapDemo(tester);

    final error = find.bySemanticsIdentifier(SemanticsIds.welcomeErrorText);
    expect(error, findsOneWidget);
    expect(
      find.descendant(
        of: error,
        matching: find.text('Gagal terhubung ke server. Coba lagi.'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    final button = tester.widget<TextButton>(
      find.descendant(
        of: find.bySemanticsIdentifier(SemanticsIds.welcomeTryDemoButton),
        matching: find.byType(TextButton),
      ),
    );
    expect(
      button.onPressed,
      isNotNull,
      reason: 'button must not stay disabled after an error',
    );
  });

  testWidgets('demo button shows the rate limit message on 429', (
    tester,
  ) async {
    await _pump(
      tester,
      FakeAuthRepository(() async => throw problemError(429, 'RATE_LIMITED')),
    );

    await _tapDemo(tester);

    final error = find.bySemanticsIdentifier(SemanticsIds.welcomeErrorText);
    expect(
      find.descendant(
        of: error,
        matching: find.text(
          'Terlalu banyak percobaan demo dari jaringan ini. Coba lagi nanti.',
        ),
      ),
      findsOneWidget,
    );
    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsNothing);
  });
}
