import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';

import 'support/fake_auth_repository.dart';
import 'support/pump_app.dart';

Future<void> _pump(WidgetTester tester, AuthRepository repo) =>
    pumpApp(tester, repo);

/// The test surface is short and wide, so the button can start below the fold.
Future<void> _tapDemo(WidgetTester tester) async {
  final button = byId(SemanticsIds.welcomeTryDemoButton);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('one tap opens Home with the sample in it', (tester) async {
    final repo = FakeAuthRepository(
      () async => fakeSession(isDemo: true, isOnboarded: false),
    )..onSwitch = (id) async => fakeSession(isDemo: true, spaceName: 'Contoh');
    await _pump(tester, repo);
    await _tapDemo(tester);

    expect(repo.demoCalls, 1);
    expect(repo.sampleKeys, hasLength(1));
    expect(byId(SemanticsIds.homeTotalText), findsOneWidget);
    expect(find.text('Contoh'), findsOneWidget);
    expect(find.textContaining('setelah 24 jam'), findsOneWidget);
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
    expect(find.textContaining('setelah 24 jam'), findsNothing);
    expect(tester.takeException(), isNull);
    final button = tester.widget<InkWell>(
      find.descendant(
        of: byId(SemanticsIds.welcomeTryDemoButton),
        matching: find.byType(InkWell),
      ),
    );
    expect(
      button.onTap,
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

  testWidgets(
    'the demo rate limit says how long to wait when the server does',
    (tester) async {
      await _pump(
        tester,
        FakeAuthRepository(
          () async => throw problemError(429, 'RATE_LIMITED', retryAfter: '30'),
        ),
      );

      await _tapDemo(tester);

      expect(
        textIn(
          SemanticsIds.welcomeErrorText,
          'Terlalu banyak percobaan. Coba lagi dalam 30 detik.',
        ),
        findsOneWidget,
      );
    },
  );
}
