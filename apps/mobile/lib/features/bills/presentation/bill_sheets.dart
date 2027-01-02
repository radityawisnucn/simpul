import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/design/joined_group.dart' show AmountText;
import '../../../core/design/motion.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../../setup/domain/money.dart';
import '../../record/presentation/categories.dart';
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
    final user = ref.watch(serverUserProvider);
    final category = user == null
        ? null
        : ref
              .watch(categoriesProvider(user))
              .value
              ?.where((c) => c.id == bill.categoryId)
              .firstOrNull
              ?.code;
    final late = bill.active && bill.nextDue.isBefore(today);
    final income = bill.kind == BillKind.income;

    final large = MediaQuery.textScalerOf(context).scale(10) > 13;
    Widget action(
      String id,
      IconData icon,
      String label,
      BillAction does, {
      Color? ink,
    }) => Semantics(
      container: true,
      identifier: id,
      child: PressScale(
        child: TextButton(
          style: TextButton.styleFrom(
            backgroundColor: colors.surface,
            foregroundColor: ink,
            minimumSize: const Size(double.infinity, 76),
            padding: const EdgeInsets.all(8),
            textStyle: theme.textTheme.titleSmall,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          onPressed: () => Navigator.pop(context, does),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Icon(icon, size: 22),
              Text(label, textAlign: TextAlign.center),
            ],
          ),
        ),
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
            if (category != null)
              NavRow(
                label: l10n.cardsCategory,
                value: categoryName(l10n, category),
              ),
            if (budget != null)
              NavRow(label: l10n.billsBudget, value: budget.name),
            if (bill.monthlyEquivalentMinor case final m?
                when bill.cycle != BillCycle.monthly)
              NavRow(label: l10n.billsMonthly, value: money(m)),
            if (bill.note case final note?)
              NavRow(label: l10n.wealthNoteAdd, value: note),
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
        Flex(
          // Under each other when the words need the room.
          direction: large ? Axis.vertical : Axis.horizontal,
          spacing: 8,
          children: [
            for (final tile in [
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
            ])
              large ? tile : Expanded(child: tile),
          ],
        ),
      ],
    );
  }
}
