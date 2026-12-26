import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view_provider.dart';
import 'goals_view.dart';
import 'target_orbit.dart';
import 'target_stack.dart';
import 'target_tickets.dart';

/// The Target tab: every savings goal, in the view the user picked
/// (ADR-0028).
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final shown = ref.watch(goalsViewProvider).value ?? GoalsView.ticket;
    final targets = envelopesOf(view).where((e) => e.target).toList();
    final muted = theme.textTheme.bodyLarge!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return SimpulPage(
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.targetsTitle,
                  style: theme.textTheme.headlineMedium,
                ),
              ),
            ),
            if (targets.isNotEmpty)
              GoalsViewPill(
                view: shown,
                onPick: ref.read(goalsViewProvider.notifier).pick,
              ),
          ],
        ),
        const SizedBox(height: 4),
        if (targets.isEmpty) ...[
          Semantics(
            container: true,
            identifier: SemanticsIds.goalsEmptyText,
            child: Text(l10n.targetsEmpty, style: muted),
          ),
          const SizedBox(height: 24),
          Semantics(
            identifier: SemanticsIds.budgetsNewTargetButton,
            child: FilledButton(
              onPressed: () => context.push('/targets/new'),
              child: Text(l10n.budgetsNewTarget),
            ),
          ),
        ] else ...[
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 260),
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [...previous, ?current],
            ),
            child: KeyedSubtree(
              key: ValueKey(shown),
              child: switch (shown) {
                GoalsView.ticket => TargetTickets(targets: targets),
                GoalsView.stack => TargetStack(targets: targets),
                GoalsView.wheel => TargetWheel(targets: targets),
              },
            ),
          ),
        ],
      ],
    );
  }
}
