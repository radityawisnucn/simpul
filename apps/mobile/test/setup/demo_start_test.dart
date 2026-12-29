import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/setup/data/onboarding_repository.dart';
import 'package:simpul/features/tour/data/tour_store.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/fake_onboarding_repository.dart';
import '../support/fake_tour_store.dart';
import '../support/pump_app.dart';

Future<FakeAuthRepository> _demo(
  WidgetTester tester, {
  FakeOnboardingRepository? onboarding,
  FakeMoneyRepository? money,
  FakeTourStore? tour,
}) async {
  final repo = FakeAuthRepository()
    ..restored = fakeSession(
      isDemo: true,
      isOnboarded: false,
      hasPassword: false,
    );
  await pumpApp(
    tester,
    repo,
    money: money,
    overrides: [
      onboardingRepositoryProvider.overrideWithValue(
        onboarding ?? FakeOnboardingRepository(),
      ),
      if (tour != null) tourStoreProvider.overrideWithValue(tour),
    ],
  );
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
    expect(byId(SemanticsIds.setupCurrencyButton), findsNothing);
  });

  testWidgets('sample data is seeded on the server, then Home reads it', (
    tester,
  ) async {
    final onboarding = FakeOnboardingRepository();
    final money = FakeMoneyRepository();
    await _demo(tester, onboarding: onboarding, money: money);
    await _tap(tester, SemanticsIds.demoStartNextButton);

    expect(onboarding.sampleKeys, hasLength(1));
    expect(money.loads, greaterThan(0));
    expect(byId(SemanticsIds.homeTotalText), findsOneWidget);
    expect(find.text('Data contoh'), findsNothing);
  });

  testWidgets('the tour starts once a demo user has taken the sample', (
    tester,
  ) async {
    await _demo(
      tester,
      money: FakeMoneyRepository(sampleMoneyView),
      tour: FakeTourStore(),
    );
    expect(find.textContaining('LANGKAH 1 DARI'), findsNothing);

    await _tap(tester, SemanticsIds.demoStartNextButton);
    expect(find.textContaining('LANGKAH 1 DARI'), findsOneWidget);
  });

  testWidgets('a failed seed says so and the retry sends the same key', (
    tester,
  ) async {
    final onboarding = FakeOnboardingRepository()
      ..sampleScript = (call) async {
        if (call == 1) throw DioException(requestOptions: RequestOptions());
      };
    await _demo(tester, onboarding: onboarding);
    await _tap(tester, SemanticsIds.demoStartNextButton);

    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsOneWidget);
    expect(byId(SemanticsIds.homeTotalText), findsNothing);

    await _tap(tester, SemanticsIds.demoStartNextButton);

    expect(onboarding.sampleKeys, hasLength(2));
    expect(onboarding.sampleKeys[1], onboarding.sampleKeys[0]);
    expect(byId(SemanticsIds.homeTotalText), findsOneWidget);
  });

  testWidgets('a rate limit on the sample says how long to wait', (
    tester,
  ) async {
    final onboarding = FakeOnboardingRepository()
      ..sampleScript = (_) async =>
          throw problemError(429, 'RATE_LIMITED', retryAfter: '30');
    await _demo(tester, onboarding: onboarding);
    await _tap(tester, SemanticsIds.demoStartNextButton);

    expect(
      find.text('Terlalu banyak percobaan. Coba lagi dalam 30 detik.'),
      findsOneWidget,
    );
  });

  testWidgets('a second tap while seeding sends nothing more', (tester) async {
    final gate = Completer<void>();
    final onboarding = FakeOnboardingRepository()
      ..sampleScript = (_) => gate.future;
    await _demo(tester, onboarding: onboarding);
    await tester.ensureVisible(byId(SemanticsIds.demoStartNextButton));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.demoStartNextButton));
    await tester.pump();
    await tester.tap(
      byId(SemanticsIds.demoStartNextButton),
      warnIfMissed: false,
    );
    await tester.pump();

    expect(onboarding.sampleKeys, hasLength(1));
    gate.complete();
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.homeTotalText), findsOneWidget);
  });

  testWidgets('starting empty leads to setup', (tester) async {
    await _demo(tester);
    await _tap(tester, SemanticsIds.demoStartEmptyItem);
    await _tap(tester, SemanticsIds.demoStartNextButton);

    expect(byId('${SemanticsIds.setupPickItem}.goals'), findsOneWidget);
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
