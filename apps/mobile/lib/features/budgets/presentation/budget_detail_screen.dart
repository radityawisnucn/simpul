import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../activity/presentation/session_transactions.dart';
import '../../home/presentation/home_blocks.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';

/// S42 and S43: one Budget, where its money is and what moved it.
class BudgetDetailScreen extends ConsumerWidget {
  const BudgetDetailScreen({super.key, required this.budgetKey});

  /// The Budget's key: the server id, the name only in the sample.
  final String budgetKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final e = envelopesOf(view).where((e) => e.key == budgetKey).firstOrNull;
    String money(int minor) =>
        formatMoney(minor, view.currency, l10n.localeName);
    final history = [
      for (final t in transactionsOf(ref, l10n))
        if (t.budget == budgetKey) t,
    ];

    Widget section(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.titleMedium),
      ),
    );

    return SimpulPage(
      compact: true,
      title: e?.name,
      backId: SemanticsIds.budgetDetailBackButton,
      onBack: () => context.go('/budgets'),
      children: e == null
          ? [Text(l10n.envelopeListEmpty)]
          : [
              RowCard(
                children: [
                  if (e.target) ...[
                    NavRow(
                      label: l10n.budgetSaved,
                      value: money(e.remainingMinor),
                    ),
                    NavRow(label: l10n.budgetGoal, value: money(e.limitMinor)),
                  ] else ...[
                    NavRow(
                      label: l10n.budgetRemaining,
                      value: money(e.remainingMinor),
                    ),
                    NavRow(
                      label: l10n.spent,
                      value: money(e.limitMinor - e.remainingMinor),
                    ),
                    NavRow(label: l10n.budgetLimit, value: money(e.limitMinor)),
                  ],
                ],
              ),
              section(l10n.budgetInWallets),
              RowCard(
                children: [
                  for (final c in e.cells)
                    NavRow(label: c.label, value: money(c.remainingMinor)),
                ],
              ),
              if (history.isNotEmpty) ...[
                section(l10n.budgetHistory),
                TransactionCard(history),
              ],
            ],
    );
  }
}
