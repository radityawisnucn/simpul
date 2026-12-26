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
Future<void> _openSheet(WidgetTester tester) async {
  final button = find.bySemanticsIdentifier(SemanticsIds.welcomeTryDemoButton);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _tapDemo(WidgetTester tester) async {
  await _openSheet(tester);
  await tester.tap(byId(SemanticsIds.welcomeDemoContinueButton));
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
    final button = tester.widget<FilledButton>(
      find.descendant(
        of: find.bySemanticsIdentifier(SemanticsIds.welcomeTryDemoButton),
        matching: find.byType(FilledButton),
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

  testWidgets('a sheet explains the demo before it starts', (tester) async {
    final repo = FakeAuthRepository(() async => fakeSession());
    await _pump(tester, repo);
    await _openSheet(tester);

    expect(find.text('Disimpan di server Simpul.'), findsOneWidget);
    expect(find.text('Dihapus otomatis setelah 24 jam.'), findsOneWidget);
    expect(find.text('Tidak bisa dijadikan akun permanen.'), findsOneWidget);
    expect(
      textIn(SemanticsIds.welcomeDemoContinueButton, 'Mulai demo'),
      findsOneWidget,
    );
    expect(repo.demoCalls, 0);
  });

  testWidgets('Cancel closes the sheet and starts nothing', (tester) async {
    final repo = FakeAuthRepository(() async => fakeSession());
    await _pump(tester, repo);
    await _openSheet(tester);
    await tester.tap(byId(SemanticsIds.welcomeDemoCancelButton));
    await tester.pumpAndSettle();

    expect(byId(SemanticsIds.welcomeDemoContinueButton), findsNothing);
    expect(repo.demoCalls, 0);
  });
}
