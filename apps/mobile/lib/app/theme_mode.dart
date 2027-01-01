import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'locale_controller.dart' show localeStorageProvider;

/// Light, dark, or what the phone is on; kept on the device.
class ThemeModePick extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';
  var _touched = false;

  @override
  ThemeMode build() {
    _load();
    return ThemeMode.system;
  }

  Future<void> _load() async {
    try {
      final saved = await ref.read(localeStorageProvider).read(key: _key);
      if (_touched || !ref.mounted) return;
      state = ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
    } on Object {
      // Unreadable storage: as the phone is, as on a new device.
    }
  }

  Future<void> pick(ThemeMode mode) async {
    _touched = true;
    state = mode;
    try {
      await ref.read(localeStorageProvider).write(key: _key, value: mode.name);
    } on Object {
      // The choice still holds for this session.
    }
  }
}

final themeModeProvider = NotifierProvider<ThemeModePick, ThemeMode>(
  ThemeModePick.new,
);
