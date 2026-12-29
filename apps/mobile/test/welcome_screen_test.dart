import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/locale_controller.dart';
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

class _NoCrypto extends FlutterSecureStorage {
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => null;

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw UnsupportedError('no crypto');
}

void _screen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('welcome shows headline and actions in Indonesian', (
    tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository());

    expect(find.text('Uangmu, diikat jadi satu simpul.'), findsOneWidget);
    expect(
      textIn(SemanticsIds.welcomeTryDemoButton, 'Coba tanpa akun'),
      findsOneWidget,
    );
    expect(textIn(SemanticsIds.welcomeLoginButton, 'Masuk'), findsOneWidget);
    expect(textIn(SemanticsIds.welcomeStartButton, 'Mulai'), findsOneWidget);
  });

  testWidgets('welcome shows English copy for en locale', (tester) async {
    await pumpApp(tester, FakeAuthRepository(), locale: const Locale('en'));

    expect(find.text('Your money, tied into one knot.'), findsOneWidget);
    expect(find.text('Try without an account'), findsOneWidget);
    expect(textIn(SemanticsIds.welcomeLoginButton, 'Log in'), findsOneWidget);
    expect(
      textIn(SemanticsIds.welcomeStartButton, 'Get started'),
      findsOneWidget,
    );
  });

  testWidgets('welcome actions lead to login and to setup, no account asked', (
    tester,
  ) async {
    _screen(tester, const Size(390, 844));
    await pumpApp(tester, FakeAuthRepository());

    await tester.tap(byId(SemanticsIds.welcomeLoginButton));
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.loginSubmitButton), findsOneWidget);

    await tester.tap(byId(SemanticsIds.loginBackButton));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.welcomeStartButton));
    await tester.pumpAndSettle();
    expect(byId('${SemanticsIds.setupPickItem}.goals'), findsOneWidget);
    expect(byId(SemanticsIds.setupLogoutButton), findsNothing);

    await tester.tap(byId(SemanticsIds.setupBackButton));
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.welcomeStartButton), findsOneWidget);
  });

  testWidgets('the four threads are named, then only the logo stays', (
    tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository(), locale: const Locale('en'));
    // The drawing has played by now.
    for (final label in ['Wallet', 'Pocket', 'Budget', 'Assets']) {
      expect(find.text(label), findsNothing);
    }
  });

  testWidgets('one tap on the language switch changes the language', (
    tester,
  ) async {
    await pumpApp(
      tester,
      FakeAuthRepository(),
      // What the browser does on plain http://: an Error, not an Exception.
      overrides: [localeStorageProvider.overrideWithValue(_NoCrypto())],
    );
    await tester.tap(byId(SemanticsIds.welcomeLanguageButton));
    await tester.pumpAndSettle();
    expect(
      ProviderScope.containerOf(
        tester.element(byId(SemanticsIds.welcomeLanguageButton)),
      ).read(localeControllerProvider).value,
      const Locale('en'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the actions end 24 px above the edge or the indicator', (
    tester,
  ) async {
    for (final inset in [0.0, 34.0]) {
      _screen(tester, const Size(390, 844));
      tester.view.padding = FakeViewPadding(bottom: inset);
      await pumpApp(tester, FakeAuthRepository());
      final words = tester.getRect(
        textIn(SemanticsIds.welcomeLoginButton, 'Masuk'),
      );
      final gap = 844 - words.bottom;
      expect(gap, inInclusiveRange(20, 40), reason: 'inset $inset');
      expect(gap, greaterThanOrEqualTo(inset));
    }
  });

  testWidgets('welcome scrolls instead of overflowing at 200% text', (
    tester,
  ) async {
    _screen(tester, const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester, FakeAuthRepository());

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(byId(SemanticsIds.welcomeLoginButton));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('splash is the wordmark on the page colour', (tester) async {
    await pumpApp(tester, _Restoring());

    expect(find.text('Simpul'), findsOneWidget);
    expect(find.bySemanticsLabel('Simpul'), findsOneWidget);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      Warna.bg,
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
