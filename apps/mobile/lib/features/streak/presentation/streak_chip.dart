import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'streak_provider.dart';

/// The flame and the count in Home's header. Hollow while nothing is recorded
/// today; absent until the count is known.
class StreakChip extends ConsumerWidget {
  const StreakChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(streakProvider(currentMonth())).value;
    if (streak == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      identifier: SemanticsIds.homeStreakButton,
      button: true,
      label: l10n.streakDays(streak.current),
      excludeSemantics: true,
      onTap: () => context.push('/streak'),
      child: TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: colors.onSurface,
          backgroundColor: colors.surface,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        icon: Icon(
          streak.recordedToday
              ? Icons.local_fire_department
              : Icons.local_fire_department_outlined,
          size: 20,
          color: streak.recordedToday ? colors.primary : null,
        ),
        label: Text('${streak.current}', textScaler: TextScaler.noScaling),
        onPressed: () => context.push('/streak'),
      ),
    );
  }
}
