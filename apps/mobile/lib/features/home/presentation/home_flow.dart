import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/design/fit_line.dart';
import '../../../core/design/range_calendar.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/design/smooth_change.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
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

/// Asks for a span of days: shortcuts and a calendar. Gives a record because
/// [period] itself is a null span; null when dismissed.
Future<(Span?,)?> pickSpan(
  BuildContext context, {
  required Span period,
  required Span current,
}) => showSimpulSheet<(Span?,)>(
  context,
  (_) => _PeriodSheet(period: period, start: current.$1, end: current.$2),
);

/// Spent and money in, over the income period or the days picked.
class HomeFlowCard extends ConsumerWidget {
  const HomeFlowCard({super.key});

  Future<void> _pick(BuildContext context, WidgetRef ref, Span current) async {
    final picked = await pickSpan(
      context,
      period: _periodOf(ref),
      current: current,
    );
    if (picked != null) ref.read(homeSpanProvider.notifier).pick(picked.$1);
  }

  static Span _periodOf(WidgetRef ref) {
    final view = ref.read(moneyViewProvider);
    return (view.periodStart!, view.periodEnd!);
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

    Widget label() {
      final day = DateFormat.MMMd(l10n.localeName);
      final (from, to) = span ?? (view.periodStart!, view.periodEnd!);
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: Semantics(
          identifier: SemanticsIds.homePeriodButton,
          button: true,
          hint: l10n.homePeriodPick,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: ref.watch(serverUserProvider) == null
                ? null
                : () => _pick(context, ref, (from, to)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    Flexible(
                      child: Semantics(
                        container: true,
                        identifier: SemanticsIds.homePeriodText,
                        child: Text(
                          l10n.homePeriod(day.format(from), day.format(to)),
                          style: muted,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.expand_more,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (dated) label(),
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
                            label: span == null
                                ? l10n.incomeThisMonth
                                : l10n.activityIncomeTotal,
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

/// Shortcuts and a calendar for the days Home counts. Pops with the span, in
/// a record because "this period" is a null span.
class _PeriodSheet extends StatefulWidget {
  const _PeriodSheet({
    required this.period,
    required this.start,
    required this.end,
  });

  final Span period;
  final DateTime start;
  final DateTime end;

  @override
  State<_PeriodSheet> createState() => _PeriodSheetState();
}

class _PeriodSheetState extends State<_PeriodSheet> {
  late var _start = widget.start;
  late DateTime? _end = widget.end;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // The period can end ahead of today; other days ahead hold nothing.
    final last = widget.period.$2.isAfter(today) ? widget.period.$2 : today;
    final presets = <(String, String, Span)>[
      ('period', l10n.periodCurrent, widget.period),
      (
        'week',
        l10n.periodWeek,
        (DateTime(now.year, now.month, now.day - 6), today),
      ),
      ('month', l10n.periodMonth, (DateTime(now.year, now.month), today)),
      (
        'lastMonth',
        l10n.periodLastMonth,
        (DateTime(now.year, now.month - 1), DateTime(now.year, now.month, 0)),
      ),
    ];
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
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (id, label, span) in presets)
              Semantics(
                identifier: '${SemanticsIds.homePeriodPresetItem}.$id',
                selected: _start == span.$1 && end == span.$2,
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: _start == span.$1 && end == span.$2
                        ? colors.onSurface
                        : colors.surface,
                    foregroundColor: _start == span.$1 && end == span.$2
                        ? colors.surface
                        : colors.onSurface,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: const StadiumBorder(),
                    textStyle: theme.textTheme.labelMedium,
                  ),
                  onPressed: () => setState(() {
                    _start = span.$1;
                    _end = span.$2;
                  }),
                  child: Text(label),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SimpulCard(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
            child: RangeCalendar(
              idPrefix: SemanticsIds.homePeriodDay,
              start: _start,
              end: end,
              last: last,
              onChanged: (start, end) => setState(() {
                _start = start;
                _end = end;
              }),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          end == null
              ? '${day.format(_start)} – ${l10n.periodPickEnd}'
              : '${day.format(_start)} – ${day.format(end)}',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        Semantics(
          identifier: SemanticsIds.homePeriodApplyButton,
          child: FilledButton(
            onPressed: fits
                ? () => Navigator.pop<(Span?,)>(context, (
                    _start == widget.period.$1 && end == widget.period.$2
                        ? null
                        : (_start, end),
                  ))
                : null,
            child: Text(l10n.periodApply),
          ),
        ),
      ],
    );
  }
}
