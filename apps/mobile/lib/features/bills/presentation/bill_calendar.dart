import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/bill.dart';
import 'bill_mark.dart';

/// The days of [month] from Monday, each a tile with the bills that fall on it
/// (ADR-0046): one mark, and "+2" for the rest.
class BillCalendar extends StatelessWidget {
  const BillCalendar({
    super.key,
    required this.month,
    required this.today,
    required this.marks,
    required this.colorOf,
    required this.onDay,
  });

  final DateTime month;
  final DateTime today;
  final List<DayMark> marks;
  final Color Function(Bill) colorOf;

  /// Called for a day that has bills.
  final void Function(DateTime day, List<DayMark> marks) onDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final first = DateTime(month.year, month.month);
    final start = DateTime(month.year, month.month, 2 - first.weekday);
    final days = DateTime(month.year, month.month + 1, 0).day;
    final weeks = (first.weekday - 1 + days + 6) ~/ 7;
    final current = DateUtils.isSameMonth(month, today);

    return Column(
      spacing: 4,
      children: [
        ExcludeSemantics(
          child: Row(
            spacing: 4,
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Container(
                    height: 24,
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(
                      shape: const StadiumBorder(),
                      color: colors.secondaryContainer,
                    ),
                    child: Text(
                      DateFormat.E(l10n.localeName).format(
                        DateTime(start.year, start.month, start.day + i),
                      ),
                      textScaler: TextScaler.noScaling,
                      style: theme.textTheme.labelMedium!.copyWith(
                        color: current && today.weekday == i + 1
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        for (var w = 0; w < weeks; w++)
          Row(
            spacing: 4,
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: _day(
                    context,
                    DateTime(start.year, start.month, start.day + w * 7 + i),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _day(BuildContext context, DateTime date) {
    if (date.month != month.month) return const SizedBox(height: 56);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // What is still due shows before what is done.
    final on = [
      for (final m in marks)
        if (DateUtils.isSameDay(m.on, date)) m,
    ]..sort((a, b) => (a.paid ? 1 : 0) - (b.paid ? 1 : 0));
    final late =
        date.isBefore(today) &&
        on.any((m) => !m.paid && m.bill.kind == BillKind.expense);
    final tap = on.isEmpty ? null : () => onDay(date, on);
    return Semantics(
      identifier:
          '${SemanticsIds.billsDayItem}.${DateFormat('yyyy-MM-dd', 'en').format(date)}',
      container: true,
      button: tap != null,
      label: l10n.billsDayCount(
        DateFormat.MMMMd(l10n.localeName).format(date),
        on.length,
      ),
      excludeSemantics: true,
      onTap: tap,
      child: Material(
        color: colors.secondaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: date == today
              ? BorderSide(color: colors.onSurface, width: 1.5)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: tap,
          child: SizedBox(
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  bottom: 5,
                  child: Text(
                    '${date.day}',
                    textScaler: TextScaler.noScaling,
                    style: theme.textTheme.labelMedium!.copyWith(
                      color: on.isEmpty
                          ? colors.onSurfaceVariant
                          : colors.onSurface,
                    ),
                  ),
                ),
                if (on.isNotEmpty)
                  Positioned(
                    top: 7,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BillMark(
                          name: on.first.bill.name,
                          color: colorOf(on.first.bill),
                          size: 24,
                          faded: on.first.paid,
                          done: on.first.paid,
                        ),
                        if (on.length > 1)
                          Transform.translate(
                            offset: const Offset(-5, 0),
                            child: _More(on.length - 1),
                          ),
                      ],
                    ),
                  ),
                if (late)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: CircleAvatar(
                      radius: 3,
                      backgroundColor: colors.error,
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

/// How many more fall on the day.
class _More extends StatelessWidget {
  const _More(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.colorScheme.onSurface,
        border: Border.all(
          color: theme.colorScheme.secondaryContainer,
          width: 1.5,
        ),
      ),
      child: Text(
        '+$count',
        textScaler: TextScaler.noScaling,
        style: theme.textTheme.labelSmall!.copyWith(
          color: theme.colorScheme.surface,
          fontSize: 10,
          height: 1,
        ),
      ),
    );
  }
}

/// The twelve months of [year] with what each still asks; the way from one
/// month to another.
class BillYear extends StatelessWidget {
  const BillYear({
    super.key,
    required this.year,
    required this.today,
    required this.amountOf,
    required this.colorsOf,
    required this.onMonth,
  });

  final int year;
  final DateTime today;

  /// Null when nothing is due.
  final String? Function(DateTime month) amountOf;

  /// One colour per bill due in the month.
  final List<Color> Function(DateTime month) colorsOf;
  final ValueChanged<DateTime> onMonth;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 6,
    children: [
      for (var row = 0; row < 4; row++)
        Row(
          spacing: 6,
          children: [
            for (var i = 1; i <= 3; i++)
              Expanded(child: _month(context, DateTime(year, row * 3 + i))),
          ],
        ),
    ],
  );

  Widget _month(BuildContext context, DateTime month) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = AppLocalizations.of(context).localeName;
    final current = DateUtils.isSameMonth(month, today);
    final past = month.isBefore(today) && !current;
    final amount = past ? null : amountOf(month);
    return MergeSemantics(
      child: Semantics(
        identifier:
            '${SemanticsIds.billsMonthItem}.${DateFormat('yyyy-MM', 'en').format(month)}',
        button: !past,
        child: Material(
          color: colors.secondaryContainer.withValues(alpha: past ? 0.4 : 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: current
                ? BorderSide(color: colors.onSurface, width: 1.5)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: past ? null : () => onMonth(month),
            child: Container(
              constraints: const BoxConstraints(minHeight: 84),
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat.MMM(locale).format(month),
                    style: theme.textTheme.titleSmall!.copyWith(
                      color: past ? colors.onSurfaceVariant : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      amount ?? '-',
                      style: theme.textTheme.labelMedium!.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (amount != null)
                    Row(
                      spacing: 3,
                      children: [
                        for (final c in colorsOf(month).take(6))
                          CircleAvatar(radius: 4, backgroundColor: c),
                      ],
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
