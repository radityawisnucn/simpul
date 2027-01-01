import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/design/drop_menu.dart';
import '../../../core/design/fit_line.dart';
import '../../../core/design/range_calendar.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/select_field.dart' show MenuRow;
import '../../../core/design/sheet.dart';
import '../../../core/design/smooth_change.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../activity/presentation/activity_period.dart';
import '../../activity/presentation/spending_chart.dart' show flowProvider;
import '../../auth/presentation/session_controller.dart';
import '../../money_view/money_view_provider.dart';
import '../../report/domain/span.dart';
import 'home_blocks.dart' show HomeChip;
import 'home_money.dart';

/// The days picked on Home; null follows the income period. It lasts while
/// the app is open and belongs to one user.
class HomeSpan extends Notifier<Span?> {
  @override
  Span? build() {
    ref.watch(sessionUserProvider);
    return null;
  }

  void pick(Span? span) => state = span;
}

final homeSpanProvider = NotifierProvider<HomeSpan, Span?>(HomeSpan.new);

/// How far back the days picked on Home may go.
const homeMonthsBack = 3;

/// Asks for a span of days on a calendar, from [first] to [last]; null when
/// dismissed.
Future<Span?> pickSpan(
  BuildContext context, {
  required Span current,
  required DateTime last,
  DateTime? first,
}) => showSimpulSheet<Span>(
  context,
  (_) => _PeriodSheet(current: current, first: first, last: last),
);

/// What the filter of Home offers; [custom] asks for the days.
enum _Preset { period, week, month, lastMonth, custom }

/// Spent and money in, over the income period or the days picked.
class HomeFlowCard extends ConsumerWidget {
  const HomeFlowCard({super.key});

  /// Activity follows, so it opens on the days Home is on.
  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    _Preset preset,
    Span period,
    Span days,
  ) async {
    var span = days;
    if (preset == _Preset.custom) {
      final today = DateUtils.dateOnly(DateTime.now());
      final picked = await pickSpan(
        context,
        current: days,
        first: monthsBefore(today, homeMonthsBack),
        // The period can end ahead of today; other days ahead hold nothing.
        last: period.$2.isAfter(today) ? period.$2 : today,
      );
      if (picked == null) return;
      span = picked;
    }
    ref.read(homeSpanProvider.notifier).pick(span == period ? null : span);
    final activity = ref.read(activityPeriodProvider.notifier);
    switch (preset) {
      case _Preset.week:
        activity.pick(ActivityPeriod.week);
      case _Preset.month:
        activity.pick(ActivityPeriod.month);
      case _Preset.period || _Preset.lastMonth || _Preset.custom:
        activity.pick(ActivityPeriod.custom, span);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final money = ref.watch(homeMoneyProvider).format(l10n.localeName);
    final dated = view.periodStart != null && view.periodEnd != null;
    final span = dated ? ref.watch(homeSpanProvider) : null;
    final flow = span == null ? null : ref.watch(flowProvider((span, null)));
    final report = flow?.value;
    final failed = flow != null && flow.hasError && !flow.isLoading;
    // While a span loads its figures are not known; the old ones would lie.
    final spent = span == null ? view.spentMinor : report?.outflowMinor;
    final income = span == null ? view.incomeMinor : report?.inflowMinor;
    final excluded = span == null
        ? view.foreignExcludedCount
        : report?.excludedCount ?? 0;
    final approximated = span == null
        ? view.approximated
        : report?.approximated ?? false;

    Widget filter() {
      final day = DateFormat.MMMd(l10n.localeName);
      final period = (view.periodStart!, view.periodEnd!);
      final now = DateTime.now();
      final today = DateUtils.dateOnly(now);
      final days = <_Preset, Span>{
        _Preset.period: period,
        _Preset.week: (DateTime(now.year, now.month, now.day - 6), today),
        _Preset.month: (DateTime(now.year, now.month), today),
        _Preset.lastMonth: monthSpan(now.year, now.month - 1),
      };
      final current = span ?? period;
      final picked =
          days.entries.where((e) => e.value == current).firstOrNull?.key ??
          _Preset.custom;
      String name(_Preset p) => switch (p) {
        _Preset.period => l10n.periodCurrent,
        _Preset.week => l10n.periodWeek,
        _Preset.month => l10n.periodMonth,
        _Preset.lastMonth => l10n.periodLastMonth,
        _Preset.custom => l10n.periodCustom,
      };
      final quiet = theme.colorScheme.onSurfaceVariant;
      // Small text, not a button to look at; 44 to the finger.
      final text = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Icon(Icons.calendar_today_outlined, size: 16, color: quiet),
              Flexible(
                child: Semantics(
                  container: true,
                  identifier: SemanticsIds.homePeriodText,
                  child: Text(
                    l10n.homePeriod(
                      day.format(current.$1),
                      day.format(current.$2),
                    ),
                    style: muted,
                  ),
                ),
              ),
              Icon(Icons.expand_more, size: 18, color: quiet),
            ],
          ),
        ),
      );
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: ref.watch(serverUserProvider) == null
            ? text
            : Semantics(
                identifier: SemanticsIds.homePeriodButton,
                child: DropMenu<_Preset>(
                  tooltip: l10n.homePeriodPick,
                  borderRadius: BorderRadius.circular(12),
                  onSelected: (p) =>
                      _pick(context, ref, p, period, days[p] ?? current),
                  itemBuilder: (context) => [
                    for (final p in _Preset.values)
                      PopupMenuItem(
                        value: p,
                        child: MenuRow(
                          id: '${SemanticsIds.homePeriodPresetItem}.${p.name}',
                          label: name(p),
                          selected: p == picked,
                        ),
                      ),
                  ],
                  child: text,
                ),
              ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (dated) filter(),
        SimpulCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: failed
                ? Column(
                    children: [
                      Text(l10n.periodFailed, textAlign: TextAlign.center),
                      Semantics(
                        identifier: SemanticsIds.homePeriodRetryButton,
                        child: TextButton(
                          onPressed: () =>
                              ref.invalidate(flowProvider((span!, null))),
                          child: Text(l10n.moneyRetry),
                        ),
                      ),
                    ],
                  )
                : IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _Flow(
                            label: l10n.spent,
                            amount: spent == null ? '…' : money(spent),
                            part: spent ?? 0,
                            whole: income ?? 0,
                            of: l10n.ofIncome,
                          ),
                        ),
                        const VerticalDivider(width: 24),
                        Expanded(
                          child: _Flow(
                            label: l10n.activityIncomeTotal,
                            amount: income == null ? '…' : money(income),
                            part: income ?? 0,
                            // The plan is for the whole period.
                            whole: span == null
                                ? view.plannedIncomeMinor
                                : null,
                            of: l10n.ofPlan,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        if (excluded > 0 || approximated)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Semantics(
              identifier: SemanticsIds.homeFlowNoteText,
              child: Text(
                [
                  if (excluded > 0) l10n.fxFlowExcluded(excluded),
                  if (approximated) l10n.fxFlowApproximated,
                ].join(' '),
                style: muted,
              ),
            ),
          ),
      ],
    );
  }
}

class _Flow extends StatelessWidget {
  const _Flow({
    required this.label,
    required this.amount,
    required this.part,
    required this.whole,
    required this.of,
  });

  final String label;
  final String amount;
  final int part;

  /// What [part] is a share of; null has nothing to compare with.
  final int? whole;
  final String of;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final all = whole;
    // Rounded half up in integers; nothing to compare with reads as 0%.
    final percent = all == null || all <= 0
        ? 0
        : (part * 100 + all ~/ 2) ~/ all;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(label, style: muted),
        FitLine(
          style: theme.textTheme.titleLarge!,
          child: SmoothChange(
            amount,
            child: Text(amount, style: theme.textTheme.titleLarge),
          ),
        ),
        if (all != null) ...[
          Wrap(
            spacing: 6,
            runSpacing: 2,
            children: [
              HomeChip(l10n.percent(percent)),
              Text(of, style: muted),
            ],
          ),
          // Bars line up when one label wraps and the other does not.
          const Spacer(),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: (percent / 100).clamp(0, 1),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
              backgroundColor: theme.colorScheme.secondaryContainer,
            ),
          ),
        ],
      ],
    );
  }
}

/// A calendar for the days Home or Activity counts, as tall in every month.
class _PeriodSheet extends StatefulWidget {
  const _PeriodSheet({
    required this.current,
    required this.first,
    required this.last,
  });

  final Span current;
  final DateTime? first;
  final DateTime last;

  @override
  State<_PeriodSheet> createState() => _PeriodSheetState();
}

class _PeriodSheetState extends State<_PeriodSheet> {
  // The days shown before may lie outside what can be picked here.
  late var _start = _within(widget.current.$1);
  late DateTime? _end = _within(widget.current.$2);

  DateTime _within(DateTime day) {
    final first = widget.first;
    if (first != null && day.isBefore(first)) return first;
    return day.isAfter(widget.last) ? widget.last : day;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final end = _end;
    final day = DateFormat.yMMMd(l10n.localeName);
    // The report covers a year at most.
    final fits = end != null && end.difference(_start).inDays <= 366;

    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.homePeriodCloseButton,
        onClose: () => Navigator.pop(context),
        middle: Text(l10n.homePeriodPick, style: theme.textTheme.titleMedium),
      ),
      children: [
        SimpulCard(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
            child: RangeCalendar(
              idPrefix: SemanticsIds.homePeriodDay,
              start: _start,
              end: end,
              first: widget.first,
              last: widget.last,
              steady: true,
              onChanged: (start, end) => setState(() {
                _start = start;
                _end = end;
              }),
            ),
          ),
        ),
        const SizedBox(height: 12),
        FitLine(
          style: theme.textTheme.bodyMedium!,
          alignment: Alignment.center,
          child: Text(
            end == null
                ? '${day.format(_start)} – ${l10n.periodPickEnd}'
                : '${day.format(_start)} – ${day.format(end)}',
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          identifier: SemanticsIds.homePeriodApplyButton,
          child: FilledButton(
            onPressed: fits
                ? () => Navigator.pop<Span>(context, (_start, end))
                : null,
            child: Text(l10n.periodApply),
          ),
        ),
      ],
    );
  }
}
