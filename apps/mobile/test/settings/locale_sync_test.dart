import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/app.dart';
import 'package:simpul/app/locale_controller.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul/features/auth/presentation/session_controller.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/settings/data/profile_repository.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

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
  List<Override> overrides = const [],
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
        ...overrides,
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

String _title(WidgetTester tester) {
  if (find.text('Settings').evaluate().isNotEmpty) return 'en';
  if (find.text('Pengaturan').evaluate().isNotEmpty) return 'id';
  throw StateError('the Settings title is on screen in neither language');
}

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

String _appLanguage(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first)).localeName;

class _BrokenStorage extends FlutterSecureStorage {
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw Exception('storage down');
}

class _SlowStorage extends FlutterSecureStorage {
  final gate = Completer<void>();

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    await gate.future;
    return null;
  }
}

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

  testWidgets(
    'a refresh in the middle of the PATCH does not bring the old language back',
    (tester) async {
      final profile = await _open(
        tester,
        session: fakeSession(locale: 'id'),
        device: 'en',
        stored: {'locale': 'id'},
      );
      // The refresh answers with the account as it was before the PATCH.
      profile.during = () => _container(
        tester,
      ).read(sessionControllerProvider.notifier).refreshAccess();
      await _pick(tester, SemanticsIds.settingsLanguageSystemOption);
      expect(profile.sent, ['en']);
      expect(_title(tester), 'en');
    },
  );

  testWidgets('unreadable storage shows the account language', (tester) async {
    await _open(
      tester,
      session: fakeSession(locale: 'en'),
      overrides: [localeStorageProvider.overrideWithValue(_BrokenStorage())],
    );
    expect(_appLanguage(tester), 'en');
  });

  testWidgets('an invalid stored value shows the account language', (
    tester,
  ) async {
    await _open(
      tester,
      session: fakeSession(locale: 'en'),
      stored: {'locale': 'xx'},
    );
    expect(_appLanguage(tester), 'en');
  });

  testWidgets('while storage is still loading the device language shows', (
    tester,
  ) async {
    final storage = _SlowStorage();
    FlutterSecureStorage.setMockInitialValues({});
    tester.platformDispatcher.localesTestValue = const [Locale('id')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository()..restored = fakeSession(locale: 'en'),
          ),
          profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
          localeStorageProvider.overrideWithValue(storage),
        ],
        child: const SimpulApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(_appLanguage(tester), 'id');
    storage.gate.complete();
    await tester.pumpAndSettle();
    expect(_appLanguage(tester), 'en');
  });

  testWidgets('a demo user choosing a language sends the PATCH', (
    tester,
  ) async {
    final profile = await _open(
      tester,
      session: fakeSession(isDemo: true, isOnboarded: false),
    );
    await _container(
      tester,
    ).read(localeControllerProvider.notifier).choose(const Locale('en'));
    expect(profile.sent, ['en']);
  });

  testWidgets('a demo user on the sample data sends no PATCH', (tester) async {
    final profile = await _open(
      tester,
      session: fakeSession(isDemo: true, isOnboarded: false),
    );
    final container = _container(tester);
    // A refresh after the PATCH would reset isOnboarded and send the demo
    // back to /setup/start.
    container.read(sampleDataProvider.notifier).use();
    await container
        .read(localeControllerProvider.notifier)
        .choose(const Locale('en'));
    await tester.pumpAndSettle();
    expect(profile.sent, isEmpty);
    expect(await const FlutterSecureStorage().read(key: 'locale'), 'en');
  });
}
