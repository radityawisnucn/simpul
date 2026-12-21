import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

Future<FakeAuthRepository> _demo(WidgetTester tester) async {
  final repo = FakeAuthRepository()
    ..restored = fakeSession(
      isDemo: true,
      isOnboarded: false,
      hasPassword: false,
    );
  await pumpApp(tester, repo);
  return repo;
}

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new demo user is asked what to start with', (tester) async {
    await _demo(tester);

    expect(find.text('Mau lihat-lihat dulu?'), findsOneWidget);
    expect(
      find.text('Akun demo dihapus otomatis setelah 24 jam.'),
      findsOneWidget,
    );
    expect(byId(SemanticsIds.setupCurrencyItem), findsNothing);
  });

  testWidgets('sample data leads to a filled Home', (tester) async {
    await _demo(tester);
    await _tap(tester, SemanticsIds.demoStartNextButton);

    expect(textIn(SemanticsIds.homeTotalText, 'Rp 9.662.500'), findsOneWidget);
    expect(
      find.text('Dana Bebas Rp 2.450.000 · aman Rp 118.000 per hari'),
      findsOneWidget,
    );
    expect(find.text('Data contoh'), findsOneWidget);
  });

  testWidgets('starting empty leads to setup', (tester) async {
    await _demo(tester);
    await _tap(tester, SemanticsIds.demoStartEmptyItem);
    await _tap(tester, SemanticsIds.demoStartNextButton);

    expect(find.text('Dua hal dulu'), findsOneWidget);
  });

  testWidgets('the demo user can log out from the choice', (tester) async {
    final repo = await _demo(tester);
    await _tap(tester, SemanticsIds.demoStartLogoutButton);

    expect(repo.logoutCalls, 1);
    expect(byId(SemanticsIds.welcomeTryDemoButton), findsOneWidget);
  });

  testWidgets('fits a small phone with large text, also in dark', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await _demo(tester);

    expect(tester.takeException(), isNull);
  });
}
