import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';

import 'support/fake_auth_repository.dart';
import 'support/pump_app.dart';

Future<void> _submit(WidgetTester tester, AuthRepository repo) async {
  await pumpApp(tester, repo);
  await tester.tap(byId(SemanticsIds.welcomeLoginButton));
  await tester.pumpAndSettle();
  await enter(tester, SemanticsIds.loginEmailInput, 'a@example.com');
  await enter(tester, SemanticsIds.loginPasswordInput, 'correct horse battery');
  await tester.tap(byId(SemanticsIds.loginSubmitButton));
  await tester.pump();
}

void main() {
  testWidgets('login shows loginInvalid on INVALID_CREDENTIALS', (
    tester,
  ) async {
    final repo = FakeAuthRepository(
      () => throw UnimplementedError(),
      () async => throw problemError(401, 'INVALID_CREDENTIALS'),
    );
    await _submit(tester, repo);
    await tester.pumpAndSettle();

    expect(
      textIn(SemanticsIds.loginErrorText, 'Email atau kata sandi salah.'),
      findsOneWidget,
    );
  });

  for (final (after, text) in [
    (null, 'Terlalu banyak percobaan. Coba lagi sebentar lagi.'),
    ('30', 'Terlalu banyak percobaan. Coba lagi dalam 30 detik.'),
    ('90', 'Terlalu banyak percobaan. Coba lagi dalam 2 menit.'),
  ]) {
    testWidgets('login rate limit with Retry-After $after', (tester) async {
      final repo = FakeAuthRepository(
        () => throw UnimplementedError(),
        () async => throw problemError(429, 'RATE_LIMITED', retryAfter: after),
      );
      await _submit(tester, repo);
      await tester.pumpAndSettle();
      expect(textIn(SemanticsIds.loginErrorText, text), findsOneWidget);
    });
  }

  testWidgets('submit disabled while loading', (tester) async {
    final pending = Completer<AuthSession>();
    final repo = FakeAuthRepository(
      () => throw UnimplementedError(),
      () => pending.future,
    );
    await _submit(tester, repo);

    final button = tester.widget<FilledButton>(
      find.descendant(
        of: byId(SemanticsIds.loginSubmitButton),
        matching: find.byType(FilledButton),
      ),
    );
    expect(button.onPressed, isNull);

    pending.complete(fakeSession(displayName: 'Rina'));
    await tester.pumpAndSettle();
    expect(textIn(SemanticsIds.homeGreetingText, 'Halo, Rina'), findsOneWidget);
    expect(repo.loginCalls, 1);
  });

  testWidgets('login only checks that fields are filled', (tester) async {
    final repo = FakeAuthRepository(
      () => throw UnimplementedError(),
      () async => throw problemError(401, 'INVALID_CREDENTIALS'),
    );
    await pumpApp(tester, repo);
    await tester.tap(byId(SemanticsIds.welcomeLoginButton));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.loginSubmitButton));
    await tester.pumpAndSettle();
    expect(
      textIn(SemanticsIds.loginEmailInput, 'Wajib diisi.'),
      findsOneWidget,
    );
    expect(repo.loginCalls, 0);

    await enter(tester, SemanticsIds.loginEmailInput, 'a@example.com');
    await enter(tester, SemanticsIds.loginPasswordInput, 'short');
    await tester.tap(byId(SemanticsIds.loginSubmitButton));
    await tester.pumpAndSettle();
    expect(repo.loginCalls, 1);
  });

  testWidgets('login back button lands on welcome', (tester) async {
    await pumpApp(tester, FakeAuthRepository());
    await tester.tap(byId(SemanticsIds.welcomeLoginButton));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.loginBackButton));
    await tester.pumpAndSettle();

    expect(byId(SemanticsIds.welcomeTryDemoButton), findsOneWidget);
  });
}
