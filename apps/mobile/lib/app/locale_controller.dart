import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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
    } on Exception {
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
    } on Exception {
      // Storage can fail (keystore, web); the choice still holds for this session.
    }
    state = AsyncData(locale);
  }
}

final localeControllerProvider =
    AsyncNotifierProvider<LocaleController, Locale?>(LocaleController.new);
