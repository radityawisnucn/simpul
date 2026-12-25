import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/bill.dart';

/// The month of [day] from Monday, each day with a mark per bill due.
class BillCalendar extends StatelessWidget {
  const BillCalendar({
    super.key,
    required this.day,
    required this.today,
    required this.dues,
    required this.colorOf,
    required this.onDay,
  });

  final DateTime day;
  final DateTime today;
  final List<Due> dues;
  final Color Function(Bill) colorOf;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = l10n.localeName;
    final first = DateTime(day.year, day.month);
    final start = DateTime(day.year, day.month, 2 - first.weekday);
    final days = DateTime(day.year, day.month + 1, 0).day;
    final weeks = (first.weekday - 1 + days + 6) ~/ 7;

    // The other month opens on today when it holds it, else on its first day.
    void month(int by) {
      final to = DateTime(day.year, day.month + by);
      onDay(to.year == today.year && to.month == today.month ? today : to);
    }

    Widget arrow(String id, IconData icon, String tip, int by) => Semantics(
      identifier: id,
      child: IconButton(
        icon: Icon(icon),
        tooltip: tip,
        onPressed: () => month(by),
      ),
    );

    return SimpulCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        child: Column(
          children: [
            Row(
              children: [
                arrow(
                  SemanticsIds.billsMonthPrevButton,
                  Icons.chevron_left,
                  l10n.billsPrevMonth,
                  -1,
                ),
                Expanded(
                  child: Text(
                    DateFormat.yMMMM(locale).format(day),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                arrow(
                  SemanticsIds.billsMonthNextButton,
                  Icons.chevron_right,
                  l10n.billsNextMonth,
                  1,
                ),
              ],
            ),
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Text(
                        DateFormat.E(locale).format(
                          DateTime(start.year, start.month, start.day + i),
                        ),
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
        ),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.date, required this.parent});

  final DateTime date;
  final BillCalendar parent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    if (date.month != parent.day.month) {
      return ExcludeSemantics(
        child: SizedBox(
          height: 52,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '${date.day}',
              textAlign: TextAlign.center,
              textScaler: TextScaler.noScaling,
              style: theme.textTheme.labelSmall!.copyWith(
                color: colors.outlineVariant,
              ),
            ),
          ),
        ),
      );
    }
    final dues = [
      for (final d in parent.dues)
        if (d.on == date) d,
    ];
    final selected = date == parent.day;
    final today = date == parent.today;
    return Semantics(
      identifier:
          '${SemanticsIds.billsDayItem}.${DateFormat('yyyy-MM-dd', 'en').format(date)}',
      button: true,
      selected: selected,
      label: l10n.billsDayCount(
        DateFormat.MMMMd(l10n.localeName).format(date),
        dues.length,
      ),
      excludeSemantics: true,
      onTap: () => parent.onDay(date),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: dues.isEmpty ? Colors.transparent : colors.secondaryContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: selected
                ? BorderSide(color: colors.onSurface, width: 2)
                : today
                ? BorderSide(color: colors.outline)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => parent.onDay(date),
            child: SizedBox(
              height: 48,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 3,
                children: [
                  Text(
                    '${date.day}',
                    textScaler: TextScaler.noScaling,
                    style: theme.textTheme.labelMedium,
                  ),
                  if (dues.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 2,
                      children: [
                        _Mark(
                          dues.first.bill.name.characters.first.toUpperCase(),
                          parent.colorOf(dues.first.bill),
                        ),
                        if (dues.length > 1)
                          Text(
                            '+${dues.length - 1}',
                            textScaler: TextScaler.noScaling,
                            style: theme.textTheme.labelSmall,
                          ),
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

class _Mark extends StatelessWidget {
  const _Mark(this.letter, this.color);

  final String letter;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 18,
    height: 18,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      letter,
      textScaler: TextScaler.noScaling,
      style: Theme.of(
        context,
      ).textTheme.labelSmall!.copyWith(color: Palet.putih, height: 1),
    ),
  );
}
