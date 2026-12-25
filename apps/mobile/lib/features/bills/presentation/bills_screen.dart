import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../auth/presentation/session_controller.dart';
import '../../../core/api_error.dart';
import '../../../core/design/color_stack.dart';
import '../../../core/design/confirm_dialog.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../../setup/domain/money.dart';
import '../domain/bill.dart';
import 'bill_calendar.dart';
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

/// S57: the month's bills as cards or on a calendar (ADR-0028).
class BillsScreen extends ConsumerStatefulWidget {
  const BillsScreen({super.key});

  @override
  ConsumerState<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends ConsumerState<BillsScreen> {
  var _calendar = false;

  /// The day picked on the calendar; null is today.
  DateTime? _day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
    final async = ref.watch(billsProvider(ref.watch(sessionUserProvider)));
    final state = async.value ?? const BillsState();
    final currency = ref.watch(moneyViewProvider).currency;
    final today = DateUtils.dateOnly(ref.watch(billsClockProvider)());
    final day = _day ?? today;
    String money(int minor) => formatMoney(minor, currency, l10n.localeName);
    // An item is in the currency of its account, not always the base one.
    String billMoney(Bill b) =>
        '${b.kind == BillKind.income ? '+' : ''}'
        '${formatMoney(b.amountMinor, b.currency, l10n.localeName)}';
    // A bill keeps its colour in every section, on the calendar too.
    Color colorOf(Bill b) =>
        stackFill(state.bills.indexWhere((x) => x.id == b.id));

    StackItem card(Bill b, {DateTime? on}) {
      final next = on == null || on == b.nextDue;
      final late = b.nextDue.isBefore(today);
      return (
        id: '${SemanticsIds.billsItem}.${b.id}',
        color: colorOf(b),
        // Only the next due date can be settled.
        onTap: b.active && next
            ? () => _settle(context, ref, b, currency, today)
            : null,
        trailing: Semantics(
          container: true,
          identifier: '${SemanticsIds.billsMoreButton}.${b.id}',
          child: IconButton(
            icon: const Icon(Icons.more_vert),
            color: Palet.putih,
            tooltip: l10n.billsMore,
            onPressed: () => _actions(context, ref, b),
          ),
        ),
        child: StackRow(
          title: b.name,
          icon: b.active && next && late ? Icons.priority_high : null,
          amount: billMoney(b),
          pill: !b.active
              ? l10n.billsPausedHint
              : next
              ? dueLabel(l10n, b, today)
              : DateFormat.MMMd(l10n.localeName).format(on),
          dimmed: !b.active || !next,
        ),
      );
    }

    Widget section(String title, List<Bill> bills) => bills.isEmpty
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
                child: Semantics(
                  header: true,
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
              ),
              ColorStack(items: [for (final b in bills) card(b)]),
            ],
          );

    List<Widget> cards() {
      final unpaid = unpaidThisMonth(state.bills, today, currency);
      final paid = state.paidInMonth(today);
      final total = unpaid + paid;
      final groups = groupBills(state.bills, today);
      return [
        SimpulCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(l10n.billsUnpaid, style: muted),
                    if (total > 0)
                      Text(
                        l10n.billsPercentPaid(
                          (BigInt.from(paid) *
                                  BigInt.from(100) ~/
                                  BigInt.from(total))
                              .toInt(),
                        ),
                        style: theme.textTheme.labelMedium,
                      ),
                  ],
                ),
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
                if (total > 0)
                  ExcludeSemantics(
                    child: LinearProgressIndicator(
                      value: paid / total,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                      backgroundColor: colors.secondaryContainer,
                    ),
                  ),
                _SummaryRow(
                  label: l10n.billsPaid,
                  value: money(paid),
                  id: SemanticsIds.billsPaidText,
                ),
                _SummaryRow(label: l10n.billsTotal, value: money(total)),
                _SummaryRow(
                  label: l10n.billsMonthly,
                  value: money(state.monthlyTotalMinor),
                  id: SemanticsIds.billsMonthlyText,
                ),
                if (state.excludesForeign)
                  Semantics(
                    identifier: SemanticsIds.billsMonthlyNoteText,
                    child: Text(l10n.billsMonthlyExcludes, style: muted),
                  ),
              ],
            ),
          ),
        ),
        section(l10n.billsOverdue, groups.overdue),
        section(l10n.billsSoon, groups.soon),
        section(l10n.billsLater, groups.later),
        section(l10n.billsIncome, groups.income),
        section(l10n.billsPaused, groups.paused),
      ];
    }

    List<Widget> calendar() {
      final dues = duesInMonth(state.bills, day);
      final onDay = [
        for (final d in dues)
          if (d.on == day) d,
      ];
      final spending = [
        for (final d in onDay)
          if (d.bill.kind == BillKind.expense) d.bill,
      ];
      final sum = spending.fold(0, (sum, b) => sum + b.amountMinor);
      return [
        BillCalendar(
          day: day,
          today: today,
          dues: dues,
          colorOf: colorOf,
          onDay: (d) => setState(() => _day = d),
        ),
        const SizedBox(height: 20),
        Semantics(
          identifier: SemanticsIds.billsDayText,
          liveRegion: true,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text(
                DateFormat.MMMMEEEEd(l10n.localeName).format(day),
                style: theme.textTheme.titleMedium,
              ),
              // Two currencies have no sum; each row shows its own amount.
              if (spending.isNotEmpty &&
                  spending.every((b) => b.currency == currency))
                Text(money(sum), style: theme.textTheme.titleMedium),
            ],
          ),
        ),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: onDay.isEmpty
              ? SizedBox(
                  key: ValueKey(day),
                  width: double.infinity,
                  child: Text(l10n.billsDayNone, style: muted),
                )
              : ColorStack(
                  key: ValueKey(day),
                  items: [for (final d in onDay) card(d.bill, on: d.on)],
                ),
        ),
      ];
    }

    Widget round(String id, IconData icon, String tip, VoidCallback onTap) =>
        Semantics(
          identifier: id,
          child: IconButton.filled(
            icon: Icon(icon),
            tooltip: tip,
            style: IconButton.styleFrom(
              fixedSize: const Size.square(44),
              backgroundColor: colors.surface,
              foregroundColor: colors.onSurface,
            ),
            onPressed: onTap,
          ),
        );

    return SimpulPage(
      title: l10n.navBills,
      backId: SemanticsIds.billsBackButton,
      onBack: () => context.canPop() ? context.pop() : context.go('/home'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (state.bills.isNotEmpty)
            round(
              SemanticsIds.billsViewButton,
              _calendar
                  ? Icons.view_agenda_outlined
                  : Icons.calendar_month_outlined,
              _calendar ? l10n.billsStack : l10n.billsCalendar,
              () => setState(() => _calendar = !_calendar),
            ),
          round(
            SemanticsIds.billsAddButton,
            Icons.add,
            l10n.billsAdd,
            () => context.push('/bills/new'),
          ),
        ],
      ),
      children: [
        if (!async.hasValue) ...[
          if (async.isLoading)
            const Center(child: CircularProgressIndicator())
          else ...[
            Semantics(
              identifier: SemanticsIds.billsLoadErrorText,
              liveRegion: true,
              child: Text(l10n.billsLoadFailed),
            ),
            const SizedBox(height: 12),
            Semantics(
              container: true,
              identifier: SemanticsIds.billsRetryButton,
              child: FilledButton(
                onPressed: () => ref.invalidate(
                  billsProvider(ref.read(sessionUserProvider)),
                ),
                child: Text(l10n.moneyRetry),
              ),
            ),
          ],
        ] else if (state.bills.isEmpty)
          Semantics(
            identifier: SemanticsIds.billsEmptyText,
            child: Text(l10n.billsEmpty, style: theme.textTheme.bodyLarge),
          )
        else if (_calendar)
          ...calendar()
        else
          ...cards(),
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
    final controller = ref.read(
      billsProvider(ref.read(sessionUserProvider)).notifier,
    );
    final paid = await showMarkPaidSheet(context, bill, bill.currency, today);
    if (paid == null || !context.mounted) return;
    final done = await _run(
      context,
      () => controller.settle(bill, paid.amountMinor, paid.on),
    );
    if (!done || !context.mounted || bill.kind != BillKind.income) return;
    // The receipt is in Free Funds now: offer to split it (S36), as after
    // an income on the record screen. The user may close it.
    final account = accountsOf(
      ref.read(moneyViewProvider),
    ).where((a) => (a.pocket ?? a.walletId) == bill.accountId).firstOrNull;
    if (account != null && account.budgeted && account.budgets.isNotEmpty) {
      context.push('/allocate?account=${bill.accountId}');
    }
  }

  /// Pause or resume, or delete after asking.
  Future<void> _actions(BuildContext context, WidgetRef ref, Bill bill) async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(
      billsProvider(ref.read(sessionUserProvider)).notifier,
    );
    final choice = await showModalBottomSheet<_Action>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              container: true,
              identifier: SemanticsIds.billsEditAction,
              child: ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.billsEdit),
                onTap: () => Navigator.pop(context, _Action.edit),
              ),
            ),
            Semantics(
              container: true,
              identifier: bill.active
                  ? SemanticsIds.billsPauseAction
                  : SemanticsIds.billsResumeAction,
              child: ListTile(
                leading: Icon(
                  bill.active ? Icons.pause_circle_outline : Icons.play_arrow,
                ),
                title: Text(bill.active ? l10n.billsPause : l10n.billsResume),
                onTap: () => Navigator.pop(context, _Action.toggle),
              ),
            ),
            Semantics(
              container: true,
              identifier: SemanticsIds.billsDeleteAction,
              child: ListTile(
                leading: const Icon(Icons.delete_outline),
                title: Text(l10n.billsDelete),
                onTap: () => Navigator.pop(context, _Action.delete),
              ),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case _Action.edit:
        await context.push('/bills/${bill.id}/edit');
      case _Action.toggle:
        await _run(context, () => controller.setActive(bill, !bill.active));
      case _Action.delete:
        final sure = await confirmDialog(
          context,
          title: l10n.billsDeleteTitle,
          body: l10n.billsDeleteBody,
          confirmLabel: l10n.billsDelete,
          confirmId: SemanticsIds.billsDeleteConfirmButton,
          cancelId: SemanticsIds.billsDeleteCancelButton,
        );
        if (sure && context.mounted) {
          await _run(context, () => controller.remove(bill));
        }
    }
  }

  /// Runs [call]; a failure becomes a message, and the controller has
  /// already reloaded the list when it says the bill changed. True when it
  /// worked.
  Future<bool> _run(BuildContext context, Future<void> Function() call) async {
    try {
      await call();
      return true;
    } catch (e) {
      if (!context.mounted) return false;
      final l10n = AppLocalizations.of(context);
      final text = switch (problemCode(e)) {
        'RECURRING_PAUSED' => l10n.billsErrorPaused,
        'VERSION_CONFLICT' || 'ARCHIVED' || 'NOT_FOUND' => l10n.billsErrorGone,
        _ => l10n.errorGeneric,
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
      return false;
    }
  }
}

enum _Action { edit, toggle, delete }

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
