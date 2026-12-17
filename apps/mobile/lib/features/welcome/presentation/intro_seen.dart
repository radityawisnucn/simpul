import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/locale_controller.dart';

const _key = 'intro_seen';

/// Whether this device has already shown the intro slides.
class IntroSeenController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    try {
      return await ref.read(localeStorageProvider).read(key: _key) != null;
    } on Exception {
      // Unreadable storage counts as seen: never trap a returning user.
      return true;
    }
  }

  Future<void> markSeen() async {
    await future;
    state = const AsyncData(true);
    try {
      await ref.read(localeStorageProvider).write(key: _key, value: '1');
    } on Exception {
      // Storage can fail (keystore, web); the intro stays skipped this session.
    }
  }
}

final introSeenProvider = AsyncNotifierProvider<IntroSeenController, bool>(
  IntroSeenController.new,
);
