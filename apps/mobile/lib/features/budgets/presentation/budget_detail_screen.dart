import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../activity/presentation/session_transactions.dart';
import '../../home/presentation/home_blocks.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../domain/target_progress.dart';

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

    final reached = e != null && targetReached(e.remainingMinor, e.limitMinor);
    final percent = e == null
        ? 0
        : targetProgressPercent(e.remainingMinor, e.limitMinor);

    return SimpulPage(
      compact: true,
      title: e?.name,
      backId: SemanticsIds.budgetDetailBackButton,
      onBack: () => context.go('/budgets'),
      children: e == null
          ? [Text(l10n.envelopeListEmpty)]
          : [
              if (e.target && e.limitMinor > 0) ...[
                Semantics(
                  identifier: SemanticsIds.budgetDetailProgressText,
                  child: Text(
                    l10n.budgetProgress(percent),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 6),
                ExcludeSemantics(
                  child: LinearProgressIndicator(
                    value: percent / 100,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                    backgroundColor: theme.colorScheme.secondaryContainer,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              RowCard(
                children: [
                  if (e.target) ...[
                    NavRow(
                      label: l10n.budgetSaved,
                      value: money(e.remainingMinor),
                    ),
                    NavRow(label: l10n.budgetGoal, value: money(e.limitMinor)),
                    if (e.targetDate != null)
                      NavRow(
                        label: l10n.targetDate,
                        value: DateFormat.yMMMMd(
                          l10n.localeName,
                        ).format(e.targetDate!),
                      ),
                    if (reached)
                      NavRow(label: l10n.budgetReached)
                    else if (e.requiredPerPeriodMinor != null)
                      Semantics(
                        identifier: SemanticsIds.budgetDetailNeededText,
                        child: NavRow(
                          label: l10n.budgetNeeded,
                          value: money(e.requiredPerPeriodMinor!),
                        ),
                      ),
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
