import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/bill.dart';
import 'bill_thread.dart' show DayMark;

/// The days of [month] from Monday; a day with a bill is filled with its
/// colour, two share the tile, a paid one is pale.
class BillCalendar extends StatelessWidget {
  const BillCalendar({
    super.key,
    required this.month,
    required this.today,
    required this.day,
    required this.marks,
    required this.colorOf,
    required this.onDay,
  });

  final DateTime month;
  final DateTime today;

  /// The picked day; null is the whole month.
  final DateTime? day;
  final List<DayMark> marks;
  final Color Function(DayMark) colorOf;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final first = DateTime(month.year, month.month);
    final start = DateTime(month.year, month.month, 2 - first.weekday);
    final days = DateTime(month.year, month.month + 1, 0).day;
    final weeks = (first.weekday - 1 + days + 6) ~/ 7;

    return Column(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    DateFormat.E(
                      l10n.localeName,
                    ).format(DateTime(start.year, start.month, start.day + i)),
                    textAlign: TextAlign.center,
                    textScaler: TextScaler.noScaling,
                    style: theme.textTheme.labelSmall!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        for (var w = 0; w < weeks; w++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: _Day(
                    date: DateTime(
                      start.year,
                      start.month,
                      start.day + w * 7 + i,
                    ),
                    parent: this,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.date, required this.parent});

  final DateTime date;
  final BillCalendar parent;

  @override
  Widget build(BuildContext context) {
    // Another month's days would look like days without a bill.
    if (date.month != parent.month.month) return const SizedBox(height: 44);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final marks = [
      for (final m in parent.marks)
        if (DateUtils.isSameDay(m.on, date)) m,
    ];
    // What is still due speaks before what is done; income is only a sign.
    final spending = [
      for (final m in marks)
        if (m.bill.kind == BillKind.expense) m,
    ]..sort((a, b) => (a.paid ? 1 : 0) - (b.paid ? 1 : 0));
    final open = spending.where((m) => !m.paid).toList();
    final fills = open.isNotEmpty ? open : spending;
    final late = open.isNotEmpty && date.isBefore(parent.today);
    final ink = late
        ? colors.onError
        : open.isNotEmpty
        ? Palet.putih
        : colors.onSurface;
    final selected = date == parent.day;
    return Semantics(
      identifier:
          '${SemanticsIds.billsDayItem}.${DateFormat('yyyy-MM-dd', 'en').format(date)}',
      button: true,
      selected: selected,
      label: l10n.billsDayCount(
        DateFormat.MMMMd(l10n.localeName).format(date),
        marks.length,
      ),
      excludeSemantics: true,
      onTap: () => parent.onDay(date),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => parent.onDay(date),
        child: Container(
          height: 40,
          margin: const EdgeInsets.all(2),
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: selected
                ? Border.all(color: colors.onSurface, width: 2)
                : date == parent.today
                ? Border.all(color: colors.outline)
                : Border.all(color: Colors.transparent),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final m in fills.take(3))
                      Expanded(
                        child: ColoredBox(
                          color: parent
                              .colorOf(m)
                              .withValues(alpha: m.paid ? 0.36 : 1),
                        ),
                      ),
                  ],
                ),
                Text.rich(
                  TextSpan(
                    text: '${date.day}',
                    children: [
                      if (marks.length > spending.length)
                        TextSpan(
                          text: '+',
                          style: TextStyle(
                            color: open.isEmpty ? colors.primary : ink,
                          ),
                        ),
                    ],
                  ),
                  textScaler: TextScaler.noScaling,
                  style: theme.textTheme.labelMedium!.copyWith(color: ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
