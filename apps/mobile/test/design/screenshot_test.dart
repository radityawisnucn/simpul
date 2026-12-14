// Renders the entry screens at the mockup size for side-by-side comparison
// (ADR-0022). Opt-in, because fonts render differently per platform:
//   flutter test --update-goldens --dart-define=SHOTS=true test/design/screenshot_test.dart
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

const _enabled = bool.fromEnvironment('SHOTS');

/// A restore that never finishes keeps the splash on screen.
class _NeverRestores extends FakeAuthRepository {
  @override
  Future<AuthSession?> restore() => Completer<AuthSession?>().future;
}

Future<void> _loadFonts() async {
  Future<ByteData> file(String path) async =>
      ByteData.sublistView(await File(path).readAsBytes());

  final text = FontLoader('PlusJakartaSans');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    text.addFont(file('assets/fonts/PlusJakartaSans-$weight.ttf'));
  }
  await text.load();
  final sdk = Platform.environment['FLUTTER_ROOT']!;
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      file('$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'),
    );
  await icons.load();
}

void main() {
  Future<void> tap(WidgetTester tester, String id) async {
    await tester.tap(byId(id));
    await tester.pumpAndSettle();
  }

  final screens = <String, Future<void> Function(WidgetTester)>{
    'welcome': (tester) async {},
    'register': (tester) => tap(tester, SemanticsIds.welcomeRegisterButton),
    'login': (tester) => tap(tester, SemanticsIds.welcomeLoginButton),
    'forgot': (tester) async {
      await tap(tester, SemanticsIds.welcomeLoginButton);
      await tap(tester, SemanticsIds.loginForgotPasswordButton);
    },
    'code': (tester) async {
      await tap(tester, SemanticsIds.welcomeLoginButton);
      await tap(tester, SemanticsIds.loginForgotPasswordButton);
      await enter(
        tester,
        SemanticsIds.forgotPasswordEmailInput,
        'a@example.com',
      );
      await tap(tester, SemanticsIds.forgotPasswordSendButton);
      await enter(tester, SemanticsIds.forgotPasswordCodeInput, '481');
      await tester.pumpAndSettle();
    },
  };

  void phone(WidgetTester tester, Brightness brightness) {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    tester.view.padding = const FakeViewPadding(top: 100, bottom: 68);
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }

  Future<void> shot(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('shots/$name.png'),
  );

  for (final brightness in Brightness.values) {
    testWidgets('splash ${brightness.name}', (tester) async {
      await tester.runAsync(_loadFonts);
      phone(tester, brightness);
      await pumpApp(tester, _NeverRestores());
      await shot('splash_${brightness.name}');
    }, skip: !_enabled);

    for (final MapEntry(:key, :value) in screens.entries) {
      testWidgets('$key ${brightness.name}', (tester) async {
        await tester.runAsync(_loadFonts);
        phone(tester, brightness);
        await pumpApp(tester, FakeAuthRepository());
        await value(tester);
        await shot('${key}_${brightness.name}');
      }, skip: !_enabled);
    }
  }
}
