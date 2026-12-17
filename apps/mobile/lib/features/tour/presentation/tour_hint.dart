import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'tour_controller.dart';

/// The line the tour shows above the keypad while the user is on Add
/// (T02). Nothing when no tour step is waiting on it. Leaving Add hands the
/// tour back whatever happened here.
class TourHint extends ConsumerStatefulWidget {
  const TourHint({super.key});

  @override
  ConsumerState<TourHint> createState() => _TourHintState();
}

class _TourHintState extends ConsumerState<TourHint> {
  late final TourController _tour;

  @override
  void initState() {
    super.initState();
    _tour = ref.read(tourProvider.notifier);
  }

  @override
  void dispose() {
    // After this frame: a provider must not change while the tree is built.
    Future.microtask(_tour.recordingEnded);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tour = ref.watch(tourProvider);
    if (tour == null || !tour.recording) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        identifier: SemanticsIds.tourHintText,
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.colorScheme.inverseSurface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            '${l10n.tourStepOf(tour.index + 1, tour.steps.length).toUpperCase()}\n${l10n.tourHint}',
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onInverseSurface,
            ),
          ),
        ),
      ),
    );
  }
}
