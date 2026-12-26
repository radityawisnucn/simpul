import 'dart:ui' show Locale;

import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../features/auth/presentation/session_controller.dart';
import '../features/money_view/money_view_provider.dart';
import '../features/settings/data/profile_repository.dart';

const _key = 'locale';
const _supported = {'id', 'en'};

final localeStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(),
);

/// The language the user picked on this device. null = follow the device.
class LocaleController extends AsyncNotifier<Locale?> {
  @override
  Future<Locale?> build() async {
    String? code;
    try {
      code = await ref.read(localeStorageProvider).read(key: _key);
    } on Object {
      // Unreadable storage: follow the device instead of failing the app.
    }
    // An old or corrupt value falls back to the device language.
    return _supported.contains(code) ? Locale(code!) : null;
  }

  Future<void> set(Locale? locale) async {
    // A late first read must not overwrite the user's choice.
    await future;
    final storage = ref.read(localeStorageProvider);
    try {
      if (locale == null) {
        await storage.delete(key: _key);
      } else {
        await storage.write(key: _key, value: locale.languageCode);
      }
    } on Object {
      // Storage can fail, on plain http:// with an Error; the choice still holds
      // for this session.
    }
    state = AsyncData(locale);
  }

  /// A pick in Settings: kept on the device, and on the account when signed
  /// in. "Follow device" saves the device language there (`en`, else `id`).
  Future<void> choose(Locale? locale) async {
    await set(locale);
    final session = ref.read(sessionControllerProvider.notifier);
    if (ref.read(sessionControllerProvider).value == null) return;
    final device = WidgetsBinding.instance.platformDispatcher.locales;
    final language = (locale ?? device.firstOrNull)?.languageCode;
    final code = language == 'en' ? 'en' : 'id';
    // Without this, "follow device" would show the stale account language.
    session.localeChanged(code);
    // The sample calls no endpoint (D-75 decision 6); the refresh after a
    // PATCH would reset isOnboarded and bounce the demo to /setup/start.
    if (ref.read(sampleDataProvider)) return;
    try {
      await ref.read(profileRepositoryProvider).setLocale(code);
      // A refresh during the call may have restored the account as it was
      // before the PATCH landed; the server now has [code].
      session.localeChanged(code);
    } on Exception {
      // The device choice stands; the account catches up on the next pick.
    }
  }
}

final localeControllerProvider =
    AsyncNotifierProvider<LocaleController, Locale?>(LocaleController.new);

/// The language the app shows: the device choice, else the account language
/// once signed in, else the device language (null). The account language is
/// never written to the device, so a later sign-out falls back to the device.
final effectiveLocaleProvider = Provider<Locale?>((ref) {
  final stored = ref.watch(localeControllerProvider);
  // Not read yet: stay on the device language rather than flash the account's.
  if (!stored.hasValue) return null;
  if (stored.value case final choice?) return choice;
  final me = ref.watch(sessionControllerProvider.select((s) => s.value));
  return me == null ? null : Locale(me.locale.name);
});
