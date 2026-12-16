import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/app.dart';
import 'package:simpul/app/locale_controller.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul/features/settings/data/profile_repository.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_profile_repository.dart';
import '../support/pump_app.dart';

/// Signed in (when [session] is given) with the device language [device] and
/// the stored choice [stored], then opens Settings.
Future<FakeProfileRepository> _open(
  WidgetTester tester, {
  AuthSession? session,
  String device = 'id',
  Map<String, String> stored = const {},
  Object? patchError,
}) async {
  FlutterSecureStorage.setMockInitialValues(Map.of(stored));
  tester.platformDispatcher.localesTestValue = [Locale(device)];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  final profile = FakeProfileRepository()..error = patchError;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository()..restored = session,
        ),
        profileRepositoryProvider.overrideWithValue(profile),
      ],
      child: const SimpulApp(),
    ),
  );
  await tester.pumpAndSettle();
  return profile;
}

Future<void> _pick(WidgetTester tester, String optionId) async {
  ProviderScope.containerOf(
    tester.element(find.byType(Scaffold).first),
  ).read(routerProvider).go('/settings');
  await tester.pumpAndSettle();
  await tester.tap(byId(SemanticsIds.settingsLanguageButton));
  await tester.pumpAndSettle();
  await tester.tap(byId(optionId));
  await tester.pumpAndSettle();
}

String _title(WidgetTester tester) =>
    find.text('Settings').evaluate().isEmpty ? 'id' : 'en';

void main() {
  testWidgets('picking English sends one PATCH with the language', (
    tester,
  ) async {
    final profile = await _open(tester, session: fakeSession());
    await _pick(tester, SemanticsIds.settingsLanguageEnOption);
    expect(profile.sent, ['en']);
    expect(_title(tester), 'en');
  });

  testWidgets('a failing PATCH keeps English on the device', (tester) async {
    final profile = await _open(
      tester,
      session: fakeSession(),
      patchError: Exception('offline'),
    );
    await _pick(tester, SemanticsIds.settingsLanguageEnOption);
    expect(profile.sent, ['en']);
    expect(_title(tester), 'en');
    expect(await const FlutterSecureStorage().read(key: 'locale'), 'en');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a fresh install shows the account language', (tester) async {
    await _open(tester, session: fakeSession(locale: 'en'));
    expect(find.text('Settings'), findsNothing);
    ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    ).read(routerProvider).go('/settings');
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    // The account language is not written as a device choice.
    expect(await const FlutterSecureStorage().read(key: 'locale'), isNull);
  });

  testWidgets('a stored device choice wins over the account language', (
    tester,
  ) async {
    await _open(
      tester,
      session: fakeSession(locale: 'en'),
      stored: {'locale': 'id'},
    );
    ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    ).read(routerProvider).go('/settings');
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan'), findsOneWidget);
  });

  testWidgets('follow device sends the device language', (tester) async {
    final profile = await _open(
      tester,
      session: fakeSession(locale: 'id'),
      device: 'en',
      stored: {'locale': 'id'},
    );
    await _pick(tester, SemanticsIds.settingsLanguageSystemOption);
    expect(profile.sent, ['en']);
    expect(_title(tester), 'en');
  });

  testWidgets('a device language other than English is sent as id', (
    tester,
  ) async {
    final profile = await _open(
      tester,
      session: fakeSession(locale: 'en'),
      device: 'fr',
      stored: {'locale': 'en'},
    );
    await _pick(tester, SemanticsIds.settingsLanguageSystemOption);
    expect(profile.sent, ['id']);
  });

  testWidgets('signed out sends nothing', (tester) async {
    final profile = await _open(tester);
    // Settings is behind sign-in, so choose through the controller.
    await ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    ).read(localeControllerProvider.notifier).choose(const Locale('en'));
    await tester.pumpAndSettle();
    expect(profile.sent, isEmpty);
    expect(await const FlutterSecureStorage().read(key: 'locale'), 'en');
  });
}
