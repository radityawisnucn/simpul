import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/message.dart';
import '../../../core/design/motion.dart';
import '../../auth/presentation/session_controller.dart';
import '../../../core/api_error.dart';
import '../../../core/design/color_stack.dart';
import '../../../core/design/confirm_sheet.dart';
import '../../../core/design/joined_group.dart' show AmountText;
import '../../../core/design/keep_height.dart';
import '../../../core/design/loading.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/domain/money.dart';
import '../../setup/domain/setup_draft.dart' show WalletType;
import '../../setup/presentation/wallet_card.dart';
import '../domain/bill.dart';
import '../domain/bill_finder.dart' show ChangedBill, FoundBill, changeKey;
import 'bill_calendar.dart';
import 'bill_icon.dart';
import 'bill_mark.dart';
import 'bill_sheets.dart';
import 'bills_controller.dart';
import 'found_bills.dart';
import 'mark_paid_sheet.dart';
import 'open_bill_card.dart';

/// The list as a stack of cards; holds while the app is open.
class BillCardsView extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
}

final billCardsViewProvider = NotifierProvider<BillCardsView, bool>(
  BillCardsView.new,
);

/// The calendar over the bills; holds while the app is open.
class BillCalendarView extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

final billCalendarViewProvider = NotifierProvider<BillCalendarView, bool>(
  BillCalendarView.new,
);

/// S57: the bills of a month or a year, on a calendar and below it as a list
/// or cards (ADR-0046).
class BillsScreen extends ConsumerStatefulWidget {
  const BillsScreen({super.key});

  @override
  ConsumerState<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends ConsumerState<BillsScreen> {
  /// Months after the current one.
  var _ahead = 0;
  var _yearly = false;

  /// The days the list is about; null for the whole month or year.
  DaySpan? _picked;

  /// The card of the stack that is open (ADR-0081), and the date it is about:
  /// once paid, the same bill is another card.
  (String id, DateTime due)? _opened;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = l10n.localeName;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
    final async = ref.watch(billsProvider(ref.watch(sessionUserProvider)));
    final state = async.value ?? const BillsState();
    final currency = ref.watch(moneyViewProvider).currency;
    final today = DateUtils.dateOnly(ref.watch(billsClockProvider)());
    final month = DateTime(today.year, today.month + _ahead);
    final cards = ref.watch(billCardsViewProvider);
    final found = ref.watch(foundBillsProvider);
    final changed = ref.watch(changedBillsProvider);
    final calendar = ref.watch(billCalendarViewProvider);
    String money(int minor, [String? of]) =>
        formatMoney(minor, of ?? currency, locale);
    // A bill keeps its colour in every place.
    Color colorOf(Bill b) => billColor(
      b.name,
      stackFill(state.bills.indexWhere((x) => x.id == b.id)),
    );

    /// One bill of the list, drawn as a row or as a card.
    ({Widget row, StackedWallet card}) entry(
      Bill b, {
      required String id,
      required String amount,
      required String? note,
      bool late = false,
      bool faded = false,
      bool inPlace = false,
    }) {
      void open() => _open(b, colorOf(b), currency, today);
      return (
        row: _BillRow(
          id: id,
          name: b.name,
          color: colorOf(b),
          detail: cycleLabel(l10n, b),
          amount: amount,
          note: note,
          late: late,
          faded: faded,
          onTap: open,
        ),
        card: (
          id: id,
          // No chip: it is not a card to pay with.
          skin: Institution(
            'bill',
            b.name,
            WalletType.cash,
            colorOf(b).toARGB32(),
          ),
          title: b.name,
          name: b.name,
          balance: amount,
          detail: note ?? cycleLabel(l10n, b),
          design: null,
          color: null,
          mark: BillGlyph(name: b.name, size: 22, color: Palet.putih),
          onTap: !inPlace
              ? open
              : () => setState(() => _opened = (id, b.nextDue)),
        ),
      );
    }

    ({Widget row, StackedWallet card}) due(MonthBill d) {
      final b = d.bill;
      final next = d.on == b.nextDue;
      return entry(
        b,
        id: '${SemanticsIds.billsItem}.${b.id}',
        // An item is in the currency of its account, not always the base one.
        amount:
            '${d.times > 1 ? '${d.times} × ' : ''}'
            '${b.kind == BillKind.income ? '+' : ''}'
            '${money(b.amountMinor, b.currency)}',
        note: !b.active
            ? null
            : next
            ? dueLabel(l10n, b, today)
            : DateFormat.MMMd(locale).format(d.on),
        late: b.active && next && d.on.isBefore(today),
        faded: !b.active,
        inPlace: b.active,
      );
    }

    /// The open card, when it is one of [bills].
    (String, Widget)? opened(List<({Widget row, StackedWallet card})> bills) {
      final card = bills
          .where((b) => b.card.id == _opened?.$1)
          .firstOrNull
          ?.card;
      if (card == null) return null;
      final id = card.id;
      final b = state.bills.firstWhere((b) => id.endsWith('.${b.id}'));
      if (b.nextDue != _opened!.$2) return null;
      return (
        id,
        OpenBillCard(
          id: id,
          bill: b,
          color: colorOf(b),
          amount: card.balance,
          due: card.detail ?? '',
          onClose: () => setState(() => _opened = null),
          onPay: () => _do(BillAction.pay, b, colorOf(b), currency, today),
          onDetail: () => _open(b, colorOf(b), currency, today),
          onEdit: () => _do(BillAction.edit, b, colorOf(b), currency, today),
        ),
      );
    }

    Widget rows(List<({Widget row, StackedWallet card})> bills) => cards
        ? WalletStack(
            cards: [for (final b in bills) b.card],
            open: opened(bills),
          )
        : RowCard(children: [for (final b in bills) b.row]);

    Widget section(
      String title,
      List<({Widget row, StackedWallet card})> bills,
    ) => bills.isEmpty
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
              rows(bills),
            ],
          );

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

    // The day may have moved on into another month with the page open.
    final picked = switch (_picked) {
      final span? when !_yearly && DateUtils.isSameMonth(span.from, month) =>
        span,
      _ => null,
    };

    Widget insight({
      required String id,
      required Widget leading,
      required String title,
      required String body,
      required (String, String, VoidCallback) yes,
      required (String, String, VoidCallback) no,
      VoidCallback? onTap,
    }) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: SimpulCard(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              MergeSemantics(
                child: Semantics(
                  identifier: id,
                  button: onTap != null,
                  child: InkWell(
                    onTap: onTap,
                    child: Row(
                      spacing: 12,
                      children: [
                        leading,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: theme.textTheme.titleMedium),
                              Text(body, style: muted),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                spacing: 8,
                children: [
                  for (final (i, (id, label, act)) in [yes, no].indexed)
                    Expanded(
                      child: Semantics(
                        container: true,
                        identifier: id,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            backgroundColor: i == 0
                                ? colors.onSurface
                                : colors.secondaryContainer,
                            foregroundColor: i == 0
                                ? colors.surface
                                : colors.onSurface,
                            textStyle: theme.textTheme.labelLarge,
                          ),
                          onPressed: act,
                          child: Text(label, textAlign: TextAlign.center),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    // What the history says about bills: some that are missing, some that cost
    // something else by now.
    final wave = ref.read(wavedBillsProvider.notifier).wave;
    final offers = SmoothSize(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, f) in found.take(2).indexed)
            insight(
              id: '${SemanticsIds.billsFoundItem}.$i',
              leading: BillMark(
                name: f.name,
                color: billColor(f.name, stackFill(i)),
              ),
              title: f.name,
              body:
                  '${l10n.billsFound} · ${money(f.amountMinor, f.currency)} · '
                  '${cycleLabel(l10n, _billOf(f))}',
              onTap: () => context.push('/bills/new', extra: f),
              yes: (
                '${SemanticsIds.billsFoundAddButton}.$i',
                l10n.billsFoundAdd,
                () => context.push('/bills/new', extra: f),
              ),
              no: (
                '${SemanticsIds.billsFoundWaveButton}.$i',
                l10n.billsFoundNot,
                () => wave(f.name),
              ),
            ),
          for (final (i, c) in changed.take(2).indexed)
            insight(
              id: '${SemanticsIds.billsChangedItem}.$i',
              leading: BillMark(name: c.bill.name, color: colorOf(c.bill)),
              title: c.amountMinor > c.bill.amountMinor
                  ? l10n.billsChangedUp(c.bill.name)
                  : l10n.billsChangedDown(c.bill.name),
              body: l10n.billsChangedBody(
                money(c.amountMinor, c.bill.currency),
                DateFormat.MMMd(locale).format(c.on),
                money(c.bill.amountMinor, c.bill.currency),
              ),
              yes: (
                '${SemanticsIds.billsChangedUpdateButton}.$i',
                l10n.billsChangedUpdate(money(c.amountMinor, c.bill.currency)),
                () => _reprice(c),
              ),
              no: (
                '${SemanticsIds.billsChangedIgnoreButton}.$i',
                l10n.billsChangedIgnore,
                () => wave(changeKey(c)),
              ),
            ),
        ],
      ),
    );

    List<Widget> page() {
      final first = _yearly ? DateTime(month.year) : month;
      final end = _yearly
          ? DateTime(month.year + 1)
          : DateTime(month.year, month.month + 1);
      final current = !today.isBefore(first);
      final bills = billsIn(state.bills, first, end, today);
      final payments = state.paymentsIn(first, end);
      final unpaid = sumOf(bills.toPay, currency);
      final paid = state.paidIn(first, end);
      final marks = _yearly
          ? const <DayMark>[]
          : <DayMark>[
              for (final d in duesInMonth(state.bills, month))
                (bill: d.bill, on: d.on, paid: false),
              for (final p in payments) (bill: p.bill, on: p.on, paid: true),
            ];

      ({Widget row, StackedWallet card}) settled(Payment p) => entry(
        state.bills.where((b) => b.id == p.bill.id).firstOrNull ?? p.bill,
        id: '${SemanticsIds.billsPaidItem}.${p.bill.id}',
        amount: money(p.amountMinor, p.bill.currency),
        note: l10n.billsPaidOn(DateFormat.MMMd(locale).format(p.on)),
        faded: true,
      );

      Widget step(String id, IconData icon, String tip, int by) => Semantics(
        identifier: id,
        child: IconButton(
          icon: Icon(icon),
          tooltip: tip,
          // What was paid before is in the history, not here.
          onPressed: by < 0 && current
              ? null
              : () => setState(() {
                  _picked = null;
                  _opened = null;
                  _ahead = _ahead + by < 0 ? 0 : _ahead + by;
                }),
        ),
      );

      /// What falls on the days picked, under their date.
      List<Widget> ofDays(DaySpan span) {
        bool on(DateTime day) {
          final d = DateUtils.dateOnly(day);
          return !d.isBefore(span.from) && !d.isAfter(span.to);
        }

        // A bill that comes back within the span is one row with a count.
        final dues = <String, MonthBill>{};
        for (final m in marks) {
          if (m.paid || !on(m.on)) continue;
          final seen = dues[m.bill.id];
          dues[m.bill.id] = seen == null
              ? (bill: m.bill, on: m.on, times: 1)
              : (bill: m.bill, on: seen.on, times: seen.times + 1);
        }
        final done = [
          for (final p in payments)
            if (on(p.on)) p,
        ];
        // Income is no part of what the days cost; two currencies have no sum.
        final costs = [
          for (final d in dues.values)
            if (d.bill.kind == BillKind.expense)
              (d.bill.currency, d.bill.amountMinor * d.times),
          for (final p in done)
            if (p.bill.kind == BillKind.expense)
              (p.bill.currency, p.amountMinor),
        ];
        final times = dues.values.fold(done.length, (n, d) => n + d.times);
        final sum =
            times > 1 &&
                costs.isNotEmpty &&
                costs.every((c) => c.$1 == costs.first.$1)
            ? money(costs.fold(0, (s, c) => s + c.$2), costs.first.$1)
            : null;
        final oneDay = span.from == span.to;
        return [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 0, 4),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(
                      oneDay
                          ? DateFormat.MMMMEEEEd(locale).format(span.from)
                          : l10n.billsDaySpan(
                              span.from.day,
                              span.to.day,
                              DateFormat.MMMM(locale).format(span.to),
                            ),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
                if (sum != null)
                  // Shrinks beside the date in large text.
                  Expanded(
                    child: Semantics(
                      container: true,
                      identifier: SemanticsIds.billsDayText,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(sum, style: theme.textTheme.titleMedium),
                      ),
                    ),
                  ),
                Semantics(
                  identifier: SemanticsIds.billsDayClearButton,
                  child: IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    tooltip: l10n.billsDayClear,
                    onPressed: () => setState(() => _picked = null),
                  ),
                ),
              ],
            ),
          ),
          if (dues.isEmpty && done.isEmpty)
            SimpulCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Semantics(
                  identifier: SemanticsIds.billsDayEmptyText,
                  child: Text(
                    l10n.billsDayNone(oneDay ? 1 : 2),
                    textAlign: TextAlign.center,
                    style: muted,
                  ),
                ),
              ),
            )
          else
            rows([
              for (final d in dues.values) due(d),
              for (final p in done) settled(p),
            ]),
        ];
      }

      return [
        SimpulCard(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _PeriodSwitch(
                            month: DateFormat.MMMM(locale).format(month),
                            year: '${month.year}',
                            yearly: _yearly,
                            onPick: (y) => setState(() {
                              _picked = null;
                              _opened = null;
                              _yearly = y;
                            }),
                          ),
                        ),
                      ),
                    ),
                    step(
                      SemanticsIds.billsMonthPrevButton,
                      Icons.chevron_left,
                      _yearly ? l10n.billsPrevYear : l10n.billsPrevMonth,
                      _yearly ? -12 : -1,
                    ),
                    step(
                      SemanticsIds.billsMonthNextButton,
                      Icons.chevron_right,
                      _yearly ? l10n.billsNextYear : l10n.billsNextMonth,
                      _yearly ? 12 : 1,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Semantics(
                    container: true,
                    identifier: SemanticsIds.billsUnpaidText,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          !current
                              ? l10n.billsComing
                              : _yearly
                              ? l10n.billsUnpaidYear
                              : l10n.billsUnpaid,
                          style: muted,
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AmountText(
                            money(unpaid),
                            style: theme.textTheme.headlineLarge!.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                        if (paid > 0)
                          Text(
                            '${l10n.targetOf(money(unpaid + paid))} · '
                            '${l10n.billsPaidShare(paid * 100 ~/ (unpaid + paid))}',
                            style: muted,
                          ),
                        if (paid > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: TweenAnimationBuilder<double>(
                                duration: motionOf(context),
                                curve: motionCurve,
                                tween: Tween(end: paid / (unpaid + paid)),
                                builder: (context, share, _) =>
                                    LinearProgressIndicator(
                                      value: share,
                                      minHeight: 8,
                                      color: colors.primary,
                                      backgroundColor:
                                          colors.secondaryContainer,
                                    ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SmoothSize(
                  child: !calendar && !_yearly
                      ? const SizedBox(width: double.infinity)
                      : Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            reverseDuration: Duration.zero,
                            layoutBuilder: (now, _) =>
                                now ?? const SizedBox.shrink(),
                            child: _yearly
                                ? BillYear(
                                    key: ValueKey(month.year),
                                    year: month.year,
                                    today: today,
                                    amountOf: (m) {
                                      final due = sumOf(
                                        billsOfMonth(
                                          state.bills,
                                          m,
                                          today,
                                        ).toPay,
                                        currency,
                                      );
                                      return due == 0 ? null : money(due);
                                    },
                                    colorsOf: (m) => [
                                      for (final d in billsOfMonth(
                                        state.bills,
                                        m,
                                        today,
                                      ).toPay)
                                        colorOf(d.bill),
                                    ],
                                    onMonth: (m) => setState(() {
                                      _yearly = false;
                                      _ahead =
                                          (m.year - today.year) * 12 +
                                          m.month -
                                          today.month;
                                    }),
                                  )
                                : BillCalendar(
                                    key: ValueKey(month),
                                    month: month,
                                    today: today,
                                    marks: marks,
                                    colorOf: colorOf,
                                    picked: picked,
                                    onPick: (span) =>
                                        setState(() => _picked = span),
                                  ),
                          ),
                        ),
                ),
                const Divider(height: 33),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    // Keys, or one figure would take the other's identifier.
                    if (current)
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
        offers,
        // As tall as it was, or the page would scroll under the finger.
        KeepHeight(
          key: ValueKey((month, _yearly)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (picked case final span?)
                ...ofDays(span)
              else ...[
                section(l10n.billsToPay, [for (final d in bills.toPay) due(d)]),
                section(l10n.billsPaid, [for (final p in payments) settled(p)]),
                section(l10n.billsLater, [for (final d in bills.later) due(d)]),
                section(l10n.billsIncome, [
                  for (final d in bills.income) due(d),
                ]),
                section(l10n.billsPaused, [
                  for (final d in bills.paused) due(d),
                ]),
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
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (state.bills.isNotEmpty && !_yearly)
            round(
              SemanticsIds.billsCalendarButton,
              calendar
                  ? Icons.event_busy_outlined
                  : Icons.calendar_month_outlined,
              l10n.billsCalendarShow,
              () {
                setState(() => _picked = null);
                ref.read(billCalendarViewProvider.notifier).toggle();
              },
            ),
          if (state.bills.isNotEmpty)
            round(
              SemanticsIds.billsViewButton,
              // What a tap brings.
              cards ? Icons.format_list_bulleted : Icons.view_agenda_outlined,
              cards ? l10n.billsAsList : l10n.billsAsCards,
              ref.read(billCardsViewProvider.notifier).toggle,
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
            Loading(
              onRetry: () =>
                  ref.invalidate(billsProvider(ref.read(sessionUserProvider))),
              child: const _Coming(),
            )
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
        ] else if (state.bills.isEmpty) ...[
          Semantics(
            identifier: SemanticsIds.billsEmptyText,
            child: Text(l10n.billsEmpty, style: theme.textTheme.bodyLarge),
          ),
          offers,
        ] else
          ...page(),
      ],
    );
  }

  /// The bill then costs what was paid last.
  Future<void> _reprice(ChangedBill c) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(billsProvider(ref.read(sessionUserProvider)).notifier)
          .edit(
            c.bill,
            BillEdit(
              name: c.bill.name,
              amountMinor: c.amountMinor,
              cycle: c.bill.cycle,
            ),
          );
    } on Object {
      showFailure(messenger, l10n.errorGeneric);
    }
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
    if (!done || !context.mounted) return;
    if (paid.update) {
      await _run(
        context,
        () => controller.edit(
          bill,
          BillEdit(
            name: bill.name,
            amountMinor: paid.amountMinor,
            cycle: bill.cycle,
          ),
        ),
        // A plain failure would read as if the payment had failed.
        failed: AppLocalizations.of(context).billsUpdateFailed,
      );
    }
    if (!context.mounted || bill.kind != BillKind.income) return;
    // The receipt is in Free Funds now: offer to split it (S36), as after
    // an income on the record screen. The user may close it.
    final account = accountsOf(
      ref.read(moneyViewProvider),
    ).where((a) => (a.pocket ?? a.walletId) == bill.accountId).firstOrNull;
    if (account != null && account.budgeted && account.budgets.isNotEmpty) {
      context.push('/allocate?account=${bill.accountId}');
    }
  }

  /// The detail, then what was picked in it.
  Future<void> _open(
    Bill bill,
    Color color,
    String currency,
    DateTime today,
  ) async {
    final choice = await showBillDetail(
      context,
      bill: bill,
      color: color,
      today: today,
    );
    if (choice == null || !mounted) return;
    await _do(choice, bill, color, currency, today);
  }

  Future<void> _do(
    BillAction choice,
    Bill bill,
    Color color,
    String currency,
    DateTime today,
  ) async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(
      billsProvider(ref.read(sessionUserProvider)).notifier,
    );
    switch (choice) {
      case BillAction.pay:
        await _settle(context, ref, bill, currency, today);
      case BillAction.edit:
        await context.push('/bills/${bill.id}/edit');
      case BillAction.toggle:
        await _run(context, () => controller.setActive(bill, !bill.active));
      case BillAction.delete:
        final sure = await confirmSheet(
          context,
          subject: BillMark(name: bill.name, color: color, size: 72),
          title: l10n.billsDeleteTitle(bill.name),
          body: l10n.billsDeleteBody,
          confirmLabel: l10n.billsDelete,
          confirmId: SemanticsIds.billsDeleteConfirmButton,
          cancelId: SemanticsIds.billsDeleteCancelButton,
        );
        if (sure && mounted) {
          await _run(context, () => controller.remove(bill));
        }
    }
  }

  /// Runs [call]; a failure becomes a message, and the controller has
  /// already reloaded the list when it says the bill changed. [failed] stands
  /// for every message. True when it worked.
  Future<bool> _run(
    BuildContext context,
    Future<void> Function() call, {
    String? failed,
  }) async {
    try {
      await call();
      return true;
    } catch (e) {
      if (!context.mounted) return false;
      final l10n = AppLocalizations.of(context);
      final text = switch (problemCode(e)) {
        'RECURRING_PAUSED' => l10n.billsErrorPaused,
        'VERSION_CONFLICT' || 'ARCHIVED' || 'NOT_FOUND' => l10n.billsErrorGone,
        _ => rateLimitMessage(l10n, e) ?? l10n.errorGeneric,
      };
      showFailure(ScaffoldMessenger.of(context), failed ?? text);
      return false;
    }
  }
}

/// The month and the list to come.
class _Coming extends StatelessWidget {
  const _Coming();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 20,
    children: [
      SkeletonCard(
        children: [
          for (var w = 0; w < 5; w++)
            Row(
              spacing: 4,
              children: [
                for (var d = 0; d < 7; d++)
                  const Expanded(child: Bone(height: 52, radius: 14)),
              ],
            ),
        ],
      ),
      const SkeletonRows(3),
    ],
  );
}

/// The month's name or the year, whichever the page shows.
class _PeriodSwitch extends StatelessWidget {
  const _PeriodSwitch({
    required this.month,
    required this.year,
    required this.yearly,
    required this.onPick,
  });

  final String month;
  final String year;
  final bool yearly;
  final ValueChanged<bool> onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (id, label, value) in [
              ('month', month, false),
              ('year', year, true),
            ])
              Semantics(
                identifier: '${SemanticsIds.billsPeriodItem}.$id',
                button: true,
                selected: value == yearly,
                child: Material(
                  color: value == yearly ? colors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => onPick(value),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      child: Text(
                        label,
                        style: theme.textTheme.labelLarge!.copyWith(
                          color: value == yearly
                              ? colors.onSurface
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One bill: its mark, when it returns, what it costs.
/// [found] as the bill it would be, for its label.
Bill _billOf(FoundBill found) => Bill(
  id: found.name,
  name: found.name,
  kind: BillKind.expense,
  amountMinor: found.amountMinor,
  cycle: found.cycle,
  nextDue: found.next,
  currency: found.currency,
);

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.id,
    required this.name,
    required this.color,
    required this.detail,
    required this.amount,
    required this.note,
    required this.late,
    required this.faded,
    required this.onTap,
  });

  final String id;
  final String name;
  final Color color;
  final String detail;
  final String amount;
  final String? note;
  final bool late;
  final bool faded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final small = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
    return MergeSemantics(
      child: Semantics(
        identifier: id,
        button: true,
        child: PressScale(
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                spacing: 12,
                children: [
                  BillMark(name: name, color: color, faded: faded),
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
