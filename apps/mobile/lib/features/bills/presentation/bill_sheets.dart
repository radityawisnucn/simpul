import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/design/joined_group.dart' show AmountText;
import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../../setup/domain/money.dart';
import '../domain/bill.dart';
import 'bill_mark.dart';

/// "3 days overdue", "Tomorrow" or the date.
String dueLabel(AppLocalizations l10n, Bill bill, DateTime today) {
  final days = bill.nextDue.difference(today).inDays;
  if (days < 0) return l10n.billsOverdueDays(-days);
  if (days == 0) return l10n.billsToday;
  if (days == 1) return l10n.billsTomorrow;
  return DateFormat.MMMd(l10n.localeName).format(bill.nextDue);
}

/// "Every Monday", "Monthly on day 5": when a bill returns.
String cycleLabel(AppLocalizations l10n, Bill bill) {
  final weekday = DateFormat.EEEE(l10n.localeName).format(bill.nextDue);
  final day = bill.anchorDay ?? bill.nextDue.day;
  return switch (bill.cycle) {
    BillCycle.weekly => l10n.billsEveryWeek(weekday),
    BillCycle.biweekly => l10n.billsEveryTwoWeeks(weekday),
    BillCycle.monthly => l10n.billsEveryMonth(day),
    BillCycle.quarterly => l10n.billsEveryQuarter(day),
    BillCycle.yearly => l10n.billsEveryYear(
      DateFormat.MMMMd(l10n.localeName).format(bill.nextDue),
    ),
  };
}

/// What to do with a bill, picked in its detail.
enum BillAction { pay, edit, toggle, delete }

/// The detail of [bill]; closes with what the user wants done.
Future<BillAction?> showBillDetail(
  BuildContext context, {
  required Bill bill,
  required Color color,
  required DateTime today,
}) => showSimpulSheet<BillAction>(
  context,
  (_) => _Detail(bill: bill, color: color, today: today),
);

class _Detail extends ConsumerWidget {
  const _Detail({required this.bill, required this.color, required this.today});

  final Bill bill;
  final Color color;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = l10n.localeName;
    String money(int minor) => formatMoney(minor, bill.currency, locale);
    final account = accountsOf(
      ref.watch(moneyViewProvider),
    ).where((a) => (a.pocket ?? a.walletId) == bill.accountId).firstOrNull;
    final budget = account?.budgets
        .where((b) => b.key == bill.budgetId)
        .firstOrNull;
    final late = bill.active && bill.nextDue.isBefore(today);
    final income = bill.kind == BillKind.income;

    Widget action(
      String id,
      IconData icon,
      String label,
      BillAction does, {
      Color? ink,
    }) => Semantics(
      container: true,
      identifier: id,
      child: ListTile(
        leading: Icon(icon, color: ink),
        title: Text(
          label,
          style: theme.textTheme.bodyLarge!.copyWith(color: ink),
        ),
        onTap: () => Navigator.pop(context, does),
      ),
    );

    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.billsDetailCloseButton,
        onClose: () => Navigator.pop(context),
        middle: const SizedBox.shrink(),
      ),
      children: [
        Center(
          child: BillMark(
            name: bill.name,
            color: color,
            size: 72,
            faded: !bill.active,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          bill.name,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: AmountText(
            '${income ? '+' : ''}${money(bill.amountMinor)}',
            style: theme.textTheme.headlineLarge!.copyWith(
              color: colors.onSurface,
            ),
          ),
        ),
        Text(
          bill.active ? dueLabel(l10n, bill, today) : l10n.billsPausedHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall!.copyWith(
            color: late ? colors.error : colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        RowCard(
          children: [
            NavRow(label: l10n.billsCycle, value: cycleLabel(l10n, bill)),
            NavRow(
              label: l10n.billsDue,
              value: DateFormat.yMMMMd(locale).format(bill.nextDue),
            ),
            if (account != null)
              NavRow(label: l10n.billsWallet, value: account.label),
            if (budget != null)
              NavRow(label: l10n.billsBudget, value: budget.name),
            if (bill.monthlyEquivalentMinor case final m?
                when bill.cycle != BillCycle.monthly)
              NavRow(label: l10n.billsMonthly, value: money(m)),
            if (bill.lastSettledAt case final at?)
              NavRow(
                label: l10n.billsLastPaid,
                value: DateFormat.yMMMMd(locale).format(at.toLocal()),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (bill.active) ...[
          Semantics(
            container: true,
            identifier: SemanticsIds.billsPayAction,
            child: FilledButton(
              onPressed: () => Navigator.pop(context, BillAction.pay),
              child: Text(income ? l10n.billsMarkReceived : l10n.billsMarkPaid),
            ),
          ),
          const SizedBox(height: 12),
        ],
        RowCard(
          children: [
            action(
              SemanticsIds.billsEditAction,
              Icons.edit_outlined,
              l10n.billsEdit,
              BillAction.edit,
            ),
            action(
              bill.active
                  ? SemanticsIds.billsPauseAction
                  : SemanticsIds.billsResumeAction,
              bill.active ? Icons.pause_circle_outline : Icons.play_arrow,
              bill.active ? l10n.billsPause : l10n.billsResume,
              BillAction.toggle,
            ),
            action(
              SemanticsIds.billsDeleteAction,
              Icons.delete_outline,
              l10n.billsDelete,
              BillAction.delete,
              ink: colors.error,
            ),
          ],
        ),
      ],
    );
  }
}

/// Several bills on one day, floating over the page: the total above, the date
/// below. Closes with the bill that was tapped.
Future<Bill?> showDayBills(
  BuildContext context, {
  required DateTime day,
  required List<DayMark> marks,
  required Color Function(Bill) colorOf,
}) => showGeneralDialog<Bill>(
  context: context,
  barrierDismissible: true,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  barrierColor: Colors.black54,
  transitionDuration: const Duration(milliseconds: 240),
  transitionBuilder: (context, animation, _, child) => FadeTransition(
    opacity: animation,
    child: ScaleTransition(
      scale: animation.drive(
        Tween(
          begin: 0.9,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
      ),
      child: child,
    ),
  ),
  pageBuilder: (context, _, _) =>
      _DayBills(day: day, marks: marks, colorOf: colorOf),
);

class _DayBills extends StatelessWidget {
  const _DayBills({
    required this.day,
    required this.marks,
    required this.colorOf,
  });

  final DateTime day;
  final List<DayMark> marks;
  final Color Function(Bill) colorOf;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // Income is no part of what the day costs; two currencies have no sum.
    final costs = [
      for (final m in marks)
        if (m.bill.kind == BillKind.expense) m.bill,
    ];
    final currencies = {for (final b in costs) b.currency};
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                if (currencies.length == 1)
                  Semantics(
                    container: true,
                    identifier: SemanticsIds.billsDayText,
                    child: Material(
                      color: colors.surface,
                      shape: const StadiumBorder(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 6,
                          children: [
                            Text(
                              l10n.billsTotal,
                              style: theme.textTheme.bodyMedium!.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  formatMoney(
                                    costs.fold(0, (s, b) => s + b.amountMinor),
                                    currencies.single,
                                    l10n.localeName,
                                  ),
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Material(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(32),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
                    child: Column(
                      spacing: 8,
                      children: [
                        for (final m in marks)
                          MergeSemantics(
                            child: Semantics(
                              identifier:
                                  '${SemanticsIds.billsDayBillItem}.${m.bill.id}',
                              button: true,
                              child: Material(
                                color: colors.secondaryContainer,
                                borderRadius: BorderRadius.circular(22),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () => Navigator.pop(context, m.bill),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      spacing: 12,
                                      children: [
                                        BillMark(
                                          name: m.bill.name,
                                          color: colorOf(m.bill),
                                          size: 32,
                                          faded: m.paid,
                                          done: m.paid,
                                        ),
                                        Expanded(
                                          child: Text(
                                            m.bill.name,
                                            style: theme.textTheme.titleMedium,
                                          ),
                                        ),
                                        Text(
                                          '${m.bill.kind == BillKind.income ? '+' : ''}'
                                          '${formatMoney(m.bill.amountMinor, m.bill.currency, l10n.localeName)}',
                                          style: theme.textTheme.bodyMedium!
                                              .copyWith(
                                                color: colors.onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormat.MMMMEEEEd(l10n.localeName).format(day),
                          style: theme.textTheme.bodySmall!.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
