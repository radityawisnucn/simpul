import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../domain/bill.dart';
import 'bills_controller.dart';
import 'mark_paid_sheet.dart';

/// "3 days overdue", "Tomorrow" or the date.
String dueLabel(AppLocalizations l10n, Bill bill, DateTime today) {
  final days = bill.nextDue.difference(today).inDays;
  if (days < 0) return l10n.billsOverdueDays(-days);
  if (days == 0) return l10n.billsToday;
  if (days == 1) return l10n.billsTomorrow;
  return DateFormat.MMMd(l10n.localeName).format(bill.nextDue);
}

/// S57: what is due, soonest first, and what the month has cost so far.
class BillsScreen extends ConsumerWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
    final state = ref.watch(billsProvider).value ?? const BillsState();
    final currency = ref.watch(moneyViewProvider).currency;
    final today = DateUtils.dateOnly(ref.watch(billsClockProvider)());
    String money(int minor) => formatMoney(minor, currency, l10n.localeName);

    final unpaid = unpaidThisMonth(state.bills, today);
    final groups = groupBills(state.bills, today);

    Widget section(String title, List<Bill> bills) {
      if (bills.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
            child: Semantics(
              header: true,
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
          ),
          RowCard(
            children: [
              for (final b in bills)
                Semantics(
                  identifier: '${SemanticsIds.billsItem}.${b.id}',
                  button: true,
                  child: InkWell(
                    onTap: () => _settle(context, ref, b, currency, today),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(b.name, style: theme.textTheme.bodyLarge),
                                Text(
                                  dueLabel(l10n, b, today),
                                  style: b.nextDue.isBefore(today)
                                      ? muted.copyWith(color: colors.error)
                                      : muted,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            b.kind == BillKind.income
                                ? '+${money(b.amountMinor)}'
                                : money(b.amountMinor),
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
    }

    return SimpulPage(
      compact: true,
      title: l10n.billsTitle,
      backId: SemanticsIds.billsBackButton,
      onBack: () => context.canPop() ? context.pop() : context.go('/home'),
      trailing: Semantics(
        identifier: SemanticsIds.billsAddButton,
        child: IconButton.filled(
          icon: const Icon(Icons.add),
          tooltip: l10n.billsAdd,
          style: IconButton.styleFrom(
            fixedSize: const Size.square(44),
            backgroundColor: colors.surface,
            foregroundColor: colors.onSurface,
          ),
          onPressed: () => context.push('/bills/new'),
        ),
      ),
      children: state.bills.isEmpty
          ? [
              Semantics(
                identifier: SemanticsIds.billsEmptyText,
                child: Text(l10n.billsEmpty, style: theme.textTheme.bodyLarge),
              ),
            ]
          : [
              SimpulCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      Text(l10n.billsUnpaid, style: muted),
                      Semantics(
                        identifier: SemanticsIds.billsUnpaidText,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            money(unpaid),
                            style: theme.textTheme.headlineLarge,
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      _SummaryRow(
                        label: l10n.billsPaid,
                        value: money(state.paidInMonth(today)),
                        id: SemanticsIds.billsPaidText,
                      ),
                      _SummaryRow(
                        label: l10n.billsTotal,
                        value: money(unpaid + state.paidInMonth(today)),
                      ),
                    ],
                  ),
                ),
              ),
              section(l10n.billsOverdue, groups.overdue),
              section(l10n.billsSoon, groups.soon),
              section(l10n.billsLater, groups.later),
              section(l10n.billsIncome, groups.income),
            ],
    );
  }

  Future<void> _settle(
    BuildContext context,
    WidgetRef ref,
    Bill bill,
    String currency,
    DateTime today,
  ) async {
    final controller = ref.read(billsProvider.notifier);
    final paid = await showMarkPaidSheet(context, bill, currency, today);
    if (paid != null) {
      await controller.settle(bill, paid.amountMinor, paid.on);
    }
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.id});

  final String label;
  final String value;
  final String? id;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 8,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyLarge!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Semantics(
          identifier: id,
          child: Text(value, style: theme.textTheme.titleMedium),
        ),
      ],
    );
  }
}
