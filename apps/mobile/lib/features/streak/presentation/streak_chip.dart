import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/semantics_ids.dart';
import '../../../core/sound.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/streak.dart';
import 'flame.dart';
import 'streak_provider.dart';
import 'streak_seen.dart';

/// The flame and the count in Home's header. A bare thread while nothing is recorded
/// today; absent until the count is known.
class StreakChip extends ConsumerWidget {
  const StreakChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(streakProvider(currentMonth())).value;
    if (streak == null) return const SizedBox.shrink();
    final level = StreakLevel.of(streak.current);
    final waits = levelWaits(ref.watch(streakSeenProvider), level);
    // Watched, not read: it has to be known before the touch.
    final sounds = ref.watch(soundOnProvider);
    void open() {
      // Inside the touch: a browser lets no sound play without one.
      if (waits && sounds) {
        ref.read(soundPlayerProvider).prepare(Sounds.streakUp);
      }
      context.push('/streak');
    }

    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      identifier: SemanticsIds.homeStreakButton,
      button: true,
      label: l10n.streakDays(streak.current),
      excludeSemantics: true,
      onTap: open,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: colors.onSurface,
          backgroundColor: colors.surface,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        icon: LiveFlame(
          level: level,
          size: 22,
          lit: streak.recordedToday,
          waits: waits,
          onCatch: waits
              ? HapticFeedback.mediumImpact
              : HapticFeedback.lightImpact,
        ),
        label: Text('${streak.current}', textScaler: TextScaler.noScaling),
        onPressed: open,
      ),
    );
  }
}
