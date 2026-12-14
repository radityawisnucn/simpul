import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/money.dart';
import 'setup_controller.dart';

/// O07: what was set up, then Home.
class DoneScreen extends ConsumerWidget {
  const DoneScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final draft = ref.watch(setupControllerProvider);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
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
      l10n.donePockets(draft.accountCount - draft.wallets.length),
      l10n.doneBudgets(draft.activeBudgets.length),
      if (budgetLeaves.isNotEmpty) l10n.freeFundsAmount(free),
    ];

    return SimpulPage(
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
        const SizedBox(height: 32),
        Center(
          child: SizedBox.square(
            dimension: 168,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ExcludeSemantics(
                  child: CircularProgressIndicator(value: 1, strokeWidth: 10),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.donePercent,
                          style: theme.textTheme.headlineLarge,
                        ),
                        Text(l10n.doneReady, style: muted),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(
            l10n.doneTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: 16),
        Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                for (final line in lines)
                  Row(
                    spacing: 12,
                    children: [
                      Icon(Icons.check_circle, color: colors.primary),
                      Expanded(child: Text(line)),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(l10n.doneNotSaved, textAlign: TextAlign.center, style: muted),
      ],
    );
  }
}
