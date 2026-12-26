import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../auth/presentation/session_controller.dart';
import '../../../core/api_error.dart';
import '../../../core/design/color_stack.dart';
import '../../../core/design/confirm_dialog.dart';
import '../../../core/design/joined_group.dart' show AmountText;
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
import 'bill_thread.dart';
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

/// S57: one month of bills (ADR-0043). The figure, the thread, the calendar
/// and the list follow the month, or the day picked in it.
class BillsScreen extends ConsumerStatefulWidget {
  const BillsScreen({super.key});

  @override
  ConsumerState<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends ConsumerState<BillsScreen> {
  /// Months after the current one.
  var _ahead = 0;

  /// The picked day; null is the whole month.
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
    final month = DateTime(today.year, today.month + _ahead);
    final day = _day;
    String money(int minor, [String? of]) =>
        formatMoney(minor, of ?? currency, l10n.localeName);
    // A bill keeps its colour in every place.
    Color colorOf(Bill b) =>
        stackFill(state.bills.indexWhere((x) => x.id == b.id));

    Widget row(MonthBill d, {bool sign = false}) {
      final b = d.bill;
      final next = d.on == b.nextDue;
      final late = b.active && next && d.on.isBefore(today);
      return _BillRow(
        id: '${SemanticsIds.billsItem}.${b.id}',
        name: b.name,
        color: colorOf(b),
        detail: cycleLabel(l10n, b),
        // An item is in the currency of its account, not always the base one.
        amount:
            '${d.times > 1 ? '${d.times} × ' : ''}${sign ? '+' : ''}'
            '${money(b.amountMinor, b.currency)}',
        note: !b.active
            ? null
            : next
            ? dueLabel(l10n, b, today)
            : DateFormat.MMMd(l10n.localeName).format(d.on),
        late: late,
        dimmed: !b.active,
        // Only the next due date can be settled.
        onTap: b.active && next
            ? () => _settle(context, ref, b, currency, today)
            : null,
        moreId: '${SemanticsIds.billsMoreButton}.${b.id}',
        onMore: () => _actions(context, ref, b),
      );
    }

    Widget paidRow(Payment p) => _BillRow(
      id: '${SemanticsIds.billsPaidItem}.${p.bill.id}',
      name: p.bill.name,
      color: colorOf(p.bill),
      detail: cycleLabel(l10n, p.bill),
      amount: money(p.amountMinor, p.bill.currency),
      note: DateFormat.MMMd(l10n.localeName).format(p.on),
      dimmed: true,
      done: true,
    );

    Widget section(String title, List<Widget> rows) => rows.isEmpty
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
              RowCard(children: rows),
            ],
          );

    List<Widget> page() {
      final bills = billsOfMonth(state.bills, month, today);
      final payments = state.paymentsIn(month)
        ..sort((a, b) => b.on.compareTo(a.on));
      final marks = <DayMark>[
        for (final d in duesInMonth(state.bills, month))
          (bill: d.bill, on: d.on, paid: false),
        for (final p in payments) (bill: p.bill, on: p.on, paid: true),
      ];
      Color markColor(DayMark m) =>
          !m.paid && m.on.isBefore(today) ? colors.error : colorOf(m.bill);
      void pick(DateTime d) => setState(() => _day = d == _day ? null : d);

      final unpaid = sumOf(bills.toPay, currency);
      final paid = state.paidInMonth(month);

      List<Bill> dueOn(BillKind kind) => [
        for (final m in marks)
          if (!m.paid && m.on == day && m.bill.kind == kind) m.bill,
      ];
      final paidOn = [
        for (final p in payments)
          if (DateUtils.isSameDay(p.on, day)) p,
      ];

      /// The day's figure and what it is: what is due, else what was paid,
      /// else what comes in. Two currencies have no sum: null.
      (String?, String) dayFigure() {
        String? sum(Iterable<(int, String)> parts, [String sign = '']) {
          final of = parts.first.$2;
          return parts.any((p) => p.$2 != of)
              ? null
              : '$sign${money(parts.fold(0, (sum, p) => sum + p.$1), of)}';
        }

        final due = dueOn(BillKind.expense);
        if (due.isNotEmpty) {
          return (
            sum(due.map((b) => (b.amountMinor, b.currency))),
            l10n.homeBillsCount(due.length),
          );
        }
        if (paidOn.isNotEmpty) {
          return (
            sum(paidOn.map((p) => (p.amountMinor, p.bill.currency))),
            l10n.billsPaid,
          );
        }
        final income = dueOn(BillKind.income);
        if (income.isNotEmpty) {
          return (
            sum(income.map((b) => (b.amountMinor, b.currency)), '+'),
            l10n.billsIncome,
          );
        }
        return (null, l10n.billsDayNone);
      }

      final (figure, note) = day != null
          ? dayFigure()
          : (
              money(unpaid),
              paid > 0 ? l10n.targetOf(money(unpaid + paid)) : '',
            );

      Widget step(String id, IconData icon, String tip, int? to) => Semantics(
        identifier: id,
        child: IconButton(
          icon: Icon(icon),
          tooltip: tip,
          onPressed: to == null
              ? null
              : () => setState(() {
                  _ahead = to;
                  _day = null;
                }),
        ),
      );

      return [
        SimpulCard(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        DateFormat.yMMMM(l10n.localeName).format(month),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    step(
                      SemanticsIds.billsMonthPrevButton,
                      Icons.chevron_left,
                      l10n.billsPrevMonth,
                      // What was paid before is in the history, not here.
                      _ahead == 0 ? null : _ahead - 1,
                    ),
                    step(
                      SemanticsIds.billsMonthNextButton,
                      Icons.chevron_right,
                      l10n.billsNextMonth,
                      _ahead + 1,
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        container: true,
                        identifier: day == null
                            ? SemanticsIds.billsUnpaidText
                            : SemanticsIds.billsDayText,
                        liveRegion: day != null,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              day != null
                                  ? DateFormat.MMMMEEEEd(
                                      l10n.localeName,
                                    ).format(day)
                                  : _ahead == 0
                                  ? l10n.billsUnpaid
                                  : l10n.billsComing,
                              style: muted,
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: AmountText(
                                figure ?? '-',
                                style: theme.textTheme.headlineLarge!.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                            Text(note, style: muted),
                          ],
                        ),
                      ),
                    ),
                    if (day != null)
                      Semantics(
                        identifier: SemanticsIds.billsDayCloseButton,
                        child: IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: l10n.billsDayClose,
                          onPressed: () => setState(() => _day = null),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                BillThread(
                  month: month,
                  today: today,
                  day: day,
                  marks: [
                    for (final m in marks)
                      if (m.bill.kind == BillKind.expense) m,
                  ],
                  colorOf: markColor,
                  onDay: (d) => setState(() => _day = d),
                ),
                const SizedBox(height: 16),
                BillCalendar(
                  month: month,
                  today: today,
                  day: day,
                  marks: marks,
                  colorOf: markColor,
                  onDay: pick,
                ),
                const Divider(height: 25),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    // Keys, or one figure would take the other's identifier.
                    if (_ahead == 0)
                      Expanded(
                        key: const ValueKey('paid'),
                        child: _Foot(
                          label: l10n.billsPaid,
                          value: money(paid),
                          id: SemanticsIds.billsPaidText,
                        ),
                      ),
                    Expanded(
                      key: const ValueKey('monthly'),
                      child: _Foot(
                        label: l10n.billsMonthly,
                        value: money(state.monthlyTotalMinor),
                        id: SemanticsIds.billsMonthlyText,
                      ),
                    ),
                  ],
                ),
                if (state.excludesForeign)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Semantics(
                      identifier: SemanticsIds.billsMonthlyNoteText,
                      child: Text(l10n.billsMonthlyExcludes, style: muted),
                    ),
                  ),
              ],
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          // The old list leaves at once: two lists would show a bill twice.
          reverseDuration: Duration.zero,
          layoutBuilder: (now, _) => now ?? const SizedBox.shrink(),
          child: Column(
            key: ValueKey((month, day)),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (day == null) ...[
                section(l10n.billsToPay, [for (final d in bills.toPay) row(d)]),
                section(l10n.billsPaid, [for (final p in payments) paidRow(p)]),
                section(l10n.billsLater, [for (final d in bills.later) row(d)]),
                section(l10n.billsIncome, [
                  for (final d in bills.income) row(d, sign: true),
                ]),
                section(l10n.billsPaused, [
                  for (final d in bills.paused)
                    row(d, sign: d.bill.kind == BillKind.income),
                ]),
              ] else if (marks.any((m) => DateUtils.isSameDay(m.on, day))) ...[
                const SizedBox(height: 16),
                RowCard(
                  children: [
                    for (final kind in BillKind.values)
                      for (final b in dueOn(kind))
                        row((
                          bill: b,
                          on: day,
                          times: 1,
                        ), sign: kind == BillKind.income),
                    for (final p in paidOn) paidRow(p),
                  ],
                ),
              ],
            ],
          ),
        ),
      ];
    }

    return SimpulPage(
      title: l10n.navBills,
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
        else
          ...page(),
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

/// One bill: its letter on its colour, when it returns, what it costs.
class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.id,
    required this.name,
    required this.color,
    required this.detail,
    required this.amount,
    required this.note,
    this.late = false,
    this.dimmed = false,
    this.done = false,
    this.onTap,
    this.moreId,
    this.onMore,
  });

  final String id;
  final String name;
  final Color color;
  final String detail;
  final String amount;
  final String? note;
  final bool late;

  /// Paid or paused: the colour steps back, the text stays readable.
  final bool dimmed;

  /// Paid: a tick in place of the letter.
  final bool done;
  final VoidCallback? onTap;
  final String? moreId;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final small = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
    final ink = dimmed ? colors.onSurface : Palet.putih;
    return Row(
      children: [
        Expanded(
          child: MergeSemantics(
            child: Semantics(
              identifier: id,
              button: onTap != null,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    16,
                    12,
                    onMore == null ? 16 : 0,
                    12,
                  ),
                  child: Row(
                    spacing: 12,
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: dimmed ? 0.36 : 1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: done
                              ? Icon(Icons.check, size: 20, color: ink)
                              : Text(
                                  name.characters.first.toUpperCase(),
                                  textScaler: TextScaler.noScaling,
                                  style: theme.textTheme.titleMedium!.copyWith(
                                    color: ink,
                                  ),
                                ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: theme.textTheme.titleMedium),
                            Text(detail, style: small),
                          ],
                        ),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 140),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                amount,
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            if (note != null)
                              Text(
                                note!,
                                textAlign: TextAlign.end,
                                style: late
                                    ? small.copyWith(color: colors.error)
                                    : small,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (onMore != null)
          Semantics(
            container: true,
            identifier: moreId,
            child: IconButton(
              icon: const Icon(Icons.more_vert),
              color: colors.onSurfaceVariant,
              tooltip: AppLocalizations.of(context).billsMore,
              onPressed: onMore,
            ),
          ),
      ],
    );
  }
}

/// A label over its figure, at the foot of the month.
class _Foot extends StatelessWidget {
  const _Foot({required this.label, required this.value, required this.id});

  final String label;
  final String value;
  final String id;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall!.copyWith(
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
