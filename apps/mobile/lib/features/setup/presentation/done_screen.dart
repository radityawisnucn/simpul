import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/money.dart';
import 'setup_controller.dart';
import 'setup_step.dart';

/// O07: what was set up, then Home.
class DoneScreen extends ConsumerWidget {
  const DoneScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // Not watched: the draft goes as this screen leaves.
    final draft = ref.read(setupControllerProvider);
    String total(Iterable<String> currencies, int Function(String) minor) => [
      for (final c in currencies) formatMoney(minor(c), c, l10n.localeName),
    ].join(', ');

    final budgetLeaves = draft.budgetLeaves;
    final free = total(
      {for (final l in budgetLeaves) l.wallet.currency},
      (c) => budgetLeaves
          .where((l) => l.wallet.currency == c)
          .fold(0, (sum, l) => sum + draft.freeFunds(l.id)),
    );
    final lines = [
      l10n.doneWallets(
        draft.wallets.length,
        total({for (final w in draft.wallets) w.currency}, draft.totalMinor),
      ),
      if (draft.accountCount > draft.wallets.length)
        l10n.donePockets(draft.accountCount - draft.wallets.length),
      if (draft.activeBudgets.isNotEmpty)
        l10n.doneBudgets(draft.activeBudgets.length),
      if (budgetLeaves.isNotEmpty) l10n.freeFundsAmount(free),
    ];

    return SetupStep(
      title: l10n.doneTitle,
      actions: [
        Semantics(
          identifier: SemanticsIds.setupDoneHomeButton,
          child: FilledButton(
            onPressed: () =>
                ref.read(sessionControllerProvider.notifier).setupFinished(),
            child: Text(l10n.doneHome),
          ),
        ),
      ],
      children: [
        for (final (i, line) in lines.indexed)
          _Reveal(
            delay: i,
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              constraints: const BoxConstraints(minHeight: 64),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                spacing: 14,
                children: [
                  Icon(Icons.check_circle, color: colors.onSurface),
                  Expanded(
                    child: Text(line, style: theme.textTheme.titleMedium),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// The lines land one after another; the button never waits for them.
class _Reveal extends StatelessWidget {
  const _Reveal({required this.delay, required this.child});

  final int delay;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final wait = 300 + delay * 260;
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: wait + 360),
      curve: Interval(wait / (wait + 360), 1, curve: Curves.easeOutCubic),
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - v)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
