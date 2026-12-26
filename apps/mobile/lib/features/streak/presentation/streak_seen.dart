import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/locale_controller.dart' show localeStorageProvider;
import '../../auth/presentation/session_controller.dart';
import '../domain/streak.dart';

/// The level that was last celebrated on this device, per user (ADR-0058).
/// Null until it is known.
class StreakSeen extends Notifier<({StreakLevel? level})?> {
  String get _key => 'streak_level_${ref.read(sessionUserProvider) ?? 'demo'}';

  @override
  ({StreakLevel? level})? build() {
    ref.watch(sessionUserProvider);
    _load(_key);
    return null;
  }

  Future<void> _load(String key) async {
    String? saved;
    try {
      saved = await ref.read(localeStorageProvider).read(key: key);
    } on Object {
      // Unreadable storage: celebrated once per session.
    }
    if (!ref.mounted || state != null || key != _key) return;
    state = (level: StreakLevel.values.asNameMap()[saved]);
  }

  Future<void> set(StreakLevel? level) async {
    if (state == (level: level)) return;
    state = (level: level);
    try {
      final storage = ref.read(localeStorageProvider);
      level == null
          ? await storage.delete(key: _key)
          : await storage.write(key: _key, value: level.name);
    } on Object {
      // It holds for this session.
    }
  }
}

final streakSeenProvider =
    NotifierProvider<StreakSeen, ({StreakLevel? level})?>(StreakSeen.new);

/// Whether [now] is a level that has not been celebrated.
bool levelWaits(({StreakLevel? level})? seen, StreakLevel? now) =>
    seen != null && now != null && now.index > (seen.level?.index ?? -1);
