import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/locale_controller.dart' show localeStorageProvider;
import 'sound_channel.dart'
    if (dart.library.js_interop) 'sound_web.dart'
    as platform;

/// Short sounds from the app's own assets (ADR-0058). A courtesy: nothing here
/// throws, and a phone on silent stays silent.
abstract interface class SoundPlayer {
  /// Call it from a tap that leads to a sound: a browser allows one only after
  /// a touch.
  void prepare(String asset);

  /// [rate] 1 is as recorded; higher is faster and higher.
  Future<void> play(String asset, {double rate = 1});
}

abstract final class Sounds {
  static const streakUp = 'assets/sounds/streak_up.wav';
}

final soundPlayerProvider = Provider<SoundPlayer>(
  (ref) => platform.soundPlayer(),
);

/// Whether the app makes sounds, kept on the device.
class SoundOn extends Notifier<bool> {
  static const _key = 'sound_off';
  var _touched = false;

  @override
  bool build() {
    _load();
    return true;
  }

  Future<void> _load() async {
    try {
      final saved = await ref.read(localeStorageProvider).read(key: _key);
      if (saved == null || _touched || !ref.mounted) return;
      state = false;
    } on Object {
      // Unreadable storage: sounds are on, as on a new device.
    }
  }

  Future<void> toggle() async {
    _touched = true;
    state = !state;
    try {
      final storage = ref.read(localeStorageProvider);
      state
          ? await storage.delete(key: _key)
          : await storage.write(key: _key, value: 'true');
    } on Object {
      // The choice still holds for this session.
    }
  }
}

final soundOnProvider = NotifierProvider<SoundOn, bool>(SoundOn.new);
