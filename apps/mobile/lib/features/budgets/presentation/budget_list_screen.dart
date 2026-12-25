import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../home/presentation/home_blocks.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/wallets_screen.dart' show DashedButton;

/// S41: every Budget with what it has left.
class BudgetListScreen extends ConsumerWidget {
  const BudgetListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final envelopes = envelopesOf(view);
    String money(int minor) =>
        formatMoney(minor, view.currency, l10n.localeName);

    return SimpulPage(
      compact: true,
      title: l10n.envelopeListTitle,
      backId: SemanticsIds.budgetsBackButton,
      onBack: () => context.go('/home'),
      children: [
        if (envelopes.isEmpty)
          Text(l10n.envelopeListEmpty)
        else ...[
          Text(l10n.budgetsTotal, style: theme.textTheme.bodySmall),
          Semantics(
            identifier: SemanticsIds.budgetsTotalText,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                money(envelopes.fold(0, (sum, e) => sum + e.remainingMinor)),
                style: theme.textTheme.headlineLarge,
              ),
            ),
          ),
          const SizedBox(height: 12),
          RowCard(
            children: [
              for (final e in envelopes)
                Semantics(
                  identifier: '${SemanticsIds.budgetsItem}.${e.key}',
                  button: true,
                  child: InkWell(
                    onTap: () =>
                        context.go('/budgets/${Uri.encodeComponent(e.key)}'),
                    child: BudgetRow(
                      BudgetView(
                        name: e.name,
                        remainingMinor: e.remainingMinor,
                        limitMinor: e.limitMinor,
                        target: e.target,
                        unfunded: e.cells.isEmpty,
                      ),
                      money,
                    ),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        // shortcut: the sample keeps money in memory and cannot hold a
        // Budget with nothing in it, so only server users get this.
        if (ref.watch(serverUserProvider) != null) ...[
          DashedButton(
            id: SemanticsIds.budgetsNewButton,
            label: l10n.budgetsNew,
            height: 52,
            onPressed: () => context.push('/envelopes/new'),
          ),
          const SizedBox(height: 8),
        ],
        DashedButton(
          id: SemanticsIds.budgetsNewTargetButton,
          label: l10n.budgetsNewTarget,
          height: 52,
          onPressed: () => context.push('/targets/new'),
        ),
      ],
    );
  }
}
