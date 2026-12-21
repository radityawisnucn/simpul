import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/row_card.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../bills/domain/bill.dart';
import '../../bills/presentation/bills_controller.dart';
import '../../bills/presentation/bills_screen.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import 'home_blocks.dart';

/// Days ahead that Home shows bills for (FR-REC-04).
const _horizonDays = 7;

/// The expenses due within a week or already late, soonest first, at most
/// three. Income and paused items are not bills to pay.
List<Bill> billsDueSoon(List<Bill> bills, DateTime today) {
  final edge = DateTime(today.year, today.month, today.day + _horizonDays);
  return ([
    for (final b in bills)
      if (b.active && b.kind == BillKind.expense && !b.nextDue.isAfter(edge)) b,
  ]..sort((a, b) => a.nextDue.compareTo(b.nextDue))).take(3).toList();
}

/// FR-REC-04: what to pay soon, under the Budgets.
class BillsDueCard extends ConsumerWidget {
  const BillsDueCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = DateUtils.dateOnly(ref.watch(billsClockProvider)());
    final due = billsDueSoon(
      ref.watch(billsProvider).value?.bills ?? const [],
      today,
    );
    if (due.isEmpty) return const SizedBox.shrink();
    final currency = ref.watch(moneyViewProvider.select((v) => v.currency));

    return Semantics(
      container: true,
      identifier: SemanticsIds.homeBillsCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.homeBillsDue,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ),
              Semantics(
                container: true,
                identifier: SemanticsIds.homeBillsAllButton,
                child: TextButton(
                  onPressed: () => context.push('/bills'),
                  child: Text(l10n.seeAll),
                ),
              ),
            ],
          ),
          SimpulCard(
            child: Column(
              children: [
                for (final (i, b) in due.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  Semantics(
                    container: true,
                    identifier: '${SemanticsIds.homeBillsItem}.${b.id}',
                    child: IconRow(
                      icon: Icons.receipt_long_outlined,
                      color: tileColor(context, i),
                      amount: formatMoney(
                        b.amountMinor,
                        currency,
                        l10n.localeName,
                      ),
                      children: [
                        Text(b.name, style: theme.textTheme.titleMedium),
                        Text(
                          dueLabel(l10n, b, today),
                          style: theme.textTheme.bodySmall!.copyWith(
                            color: b.nextDue.isBefore(today)
                                ? theme.colorScheme.error
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
