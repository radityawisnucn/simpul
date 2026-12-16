import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/app.dart';
import 'package:simpul/app/locale_controller.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

Future<Locale?> _load() async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  return container.read(localeControllerProvider.future);
}

String _localeNameOf(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first)).localeName;

class _ThrowingStorage extends FlutterSecureStorage {
  _ThrowingStorage({this.failRead = false});

  final bool failRead;

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => failRead ? throw Exception('storage down') : null;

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
  }) async => throw Exception('storage down');

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw Exception('storage down');
}

void main() {
  test('stored id is loaded', () async {
    FlutterSecureStorage.setMockInitialValues({'locale': 'id'});
    expect(await _load(), const Locale('id'));
  });

  test('unknown value follows the device', () async {
    FlutterSecureStorage.setMockInitialValues({'locale': 'fr'});
    expect(await _load(), isNull);
  });

  test('set(en) persists and set(null) deletes', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(localeControllerProvider.future);

    await container
        .read(localeControllerProvider.notifier)
        .set(const Locale('en'));
    expect(await _load(), const Locale('en'));

    await container.read(localeControllerProvider.notifier).set(null);
    expect(await _load(), isNull);
    expect(
      await const FlutterSecureStorage().containsKey(key: 'locale'),
      false,
    );
  });

  test('set keeps the choice for the session when storage throws', () async {
    final container = ProviderContainer(
      overrides: [localeStorageProvider.overrideWithValue(_ThrowingStorage())],
    );
    addTearDown(container.dispose);
    await container.read(localeControllerProvider.future);

    await container
        .read(localeControllerProvider.notifier)
        .set(const Locale('en'));

    expect(container.read(localeControllerProvider).value, const Locale('en'));
  });

  test('a failing read follows the device and set still applies', () async {
    final container = ProviderContainer(
      overrides: [
        localeStorageProvider.overrideWithValue(
          _ThrowingStorage(failRead: true),
        ),
      ],
    );
    addTearDown(container.dispose);
    expect(await container.read(localeControllerProvider.future), isNull);

    await container
        .read(localeControllerProvider.notifier)
        .set(const Locale('en'));

    expect(container.read(localeControllerProvider).value, const Locale('en'));
  });

  testWidgets('SimpulApp follows the stored choice', (tester) async {
    FlutterSecureStorage.setMockInitialValues({'locale': 'en'});
    await tester.pumpWidget(const ProviderScope(child: SimpulApp()));
    await tester.pumpAndSettle();
    expect(_localeNameOf(tester), 'en');
  });

  testWidgets('a pinned locale wins over the stored choice', (tester) async {
    FlutterSecureStorage.setMockInitialValues({'locale': 'en'});
    await tester.pumpWidget(
      const ProviderScope(child: SimpulApp(locale: Locale('id'))),
    );
    await tester.pumpAndSettle();
    expect(_localeNameOf(tester), 'id');
  });
}
