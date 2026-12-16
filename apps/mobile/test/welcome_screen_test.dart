import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/tokens.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';

import 'support/fake_auth_repository.dart';
import 'support/pump_app.dart';

/// Session restore never finishes, so the app stays on the splash.
class _Restoring extends FakeAuthRepository {
  @override
  Future<AuthSession?> restore() => Completer<AuthSession?>().future;
}

void _screen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

double _artHeight(WidgetTester tester) =>
    tester.getTopLeft(find.text('Budget')).dy -
    tester.getTopLeft(find.text('Wallet')).dy;

void main() {
  testWidgets('welcome shows headline, actions and notice in Indonesian', (
    tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository());

    expect(find.text('Uangmu, diikat jadi satu simpul.'), findsOneWidget);
    expect(
      find.text(
        'Pencatat keuangan pribadi. Bukan bank. Tidak ada uang yang berpindah.',
      ),
      findsOneWidget,
    );
    expect(byId(SemanticsIds.welcomeNoticeText), findsOneWidget);
    expect(
      textIn(SemanticsIds.welcomeTryDemoButton, 'Coba tanpa akun'),
      findsOneWidget,
    );
    expect(textIn(SemanticsIds.welcomeLoginButton, 'Masuk'), findsOneWidget);
    expect(textIn(SemanticsIds.welcomeRegisterButton, 'Mulai'), findsOneWidget);
  });

  testWidgets('welcome shows English copy for en locale', (tester) async {
    await pumpApp(tester, FakeAuthRepository(), locale: const Locale('en'));

    expect(find.text('Your money, tied into one knot.'), findsOneWidget);
    expect(find.text('Try without an account'), findsOneWidget);
    expect(textIn(SemanticsIds.welcomeLoginButton, 'Log in'), findsOneWidget);
    expect(
      textIn(SemanticsIds.welcomeRegisterButton, 'Get started'),
      findsOneWidget,
    );
  });

  testWidgets('welcome actions lead to login and register', (tester) async {
    _screen(tester, const Size(390, 844));
    await pumpApp(tester, FakeAuthRepository());

    await tester.tap(byId(SemanticsIds.welcomeLoginButton));
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.loginSubmitButton), findsOneWidget);

    await tester.tap(byId(SemanticsIds.loginBackButton));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.welcomeRegisterButton));
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.registerSubmitButton), findsOneWidget);
  });

  testWidgets('knot art labels the four threads and is silent', (tester) async {
    await pumpApp(tester, FakeAuthRepository());

    for (final label in ['Wallet', 'Pocket', 'Budget', 'Aset']) {
      expect(find.text(label), findsOneWidget);
      expect(find.bySemanticsLabel(label), findsNothing);
    }
  });

  testWidgets('knot art is full size on a tall screen', (tester) async {
    _screen(tester, const Size(390, 844));
    await pumpApp(tester, FakeAuthRepository());

    expect(_artHeight(tester), moreOrLessEquals(372));
  });

  testWidgets('knot art shrinks on a short screen', (tester) async {
    _screen(tester, const Size(375, 667));
    await pumpApp(tester, FakeAuthRepository());

    expect(_artHeight(tester), lessThan(300));
  });

  testWidgets('welcome scrolls instead of overflowing at 200% text', (
    tester,
  ) async {
    _screen(tester, const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester, FakeAuthRepository());

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(byId(SemanticsIds.welcomeNoticeText));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('splash is the wordmark on primary', (tester) async {
    await pumpApp(tester, _Restoring());

    expect(find.text('Simpul'), findsOneWidget);
    expect(find.bySemanticsLabel('Simpul'), findsOneWidget);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      Warna.primary,
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
