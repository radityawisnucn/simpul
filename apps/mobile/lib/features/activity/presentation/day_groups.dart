import 'package:flutter/material.dart';

import '../../../core/design/appear.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../home/presentation/home_blocks.dart';
import '../../money_view/money_view.dart';

/// [rows] per day, newest day first.
List<(int, List<TransactionView>)> byDay(List<TransactionView> rows) {
  final days = <int, List<TransactionView>>{};
  for (final t in rows) {
    days.putIfAbsent(t.daysAgo, () => []).add(t);
  }
  return [for (final day in days.keys.toList()..sort()) (day, days[day]!)];
}

/// [rows] with a card per day, newest day first, and what the day came to.
class DayGroups extends StatelessWidget {
  const DayGroups(
    this.rows, {
    super.key,
    required this.currency,
    this.most,
    this.partial = false,
    this.arriving = false,
  });

  final List<TransactionView> rows;

  /// A page came: days that were not here yet come in softly.
  final bool arriving;

  /// Rows shown at most, the newest; a day still counts all of its own.
  final int? most;

  /// Older rows are still to come, perhaps of the last day in [rows].
  final bool partial;

  /// The one the days are added up in.
  final String currency;

  @override
  Widget build(BuildContext context) {
    var left = most ?? rows.length;
    final groups = <Widget>[];
    final days = byDay(rows);
    for (final (i, (day, rows)) in days.indexed) {
      if (left <= 0) break;
      groups.add(
        Appear(
          key: ValueKey(day),
          index: 0,
          still: !arriving,
          child: DayGroup(
            day,
            rows,
            currency: currency,
            most: left,
            partial: partial && i == days.length - 1,
          ),
        ),
      );
      left -= rows.length;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: groups,
    );
  }
}

/// One day of [DayGroups]; [day] counts back from today.
class DayGroup extends StatelessWidget {
  const DayGroup(
    this.day,
    this.rows, {
    super.key,
    required this.currency,
    this.most,
    this.partial = false,
  });

  final int day;
  final List<TransactionView> rows;
  final String currency;

  /// See [DayGroups.most].
  final int? most;

  /// Not all of the day is here yet: its total would be wrong.
  final bool partial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              Semantics(
                header: true,
                child: Text(switch (day) {
                  0 => l10n.activityToday,
                  1 => l10n.activityYesterday,
                  _ => l10n.activityDaysAgo(day),
                }, style: theme.textTheme.titleMedium),
              ),
              if (!partial)
                Text(
                  signedMoney(
                    // Transfers move money, they do not add or take any;
                    // nor do corrections and what was voided.
                    rows
                        .where(
                          (t) =>
                              t.counts && !t.transfer && t.currency == currency,
                        )
                        .fold(0, (sum, t) => sum + t.amountMinor),
                    currency,
                    l10n.localeName,
                  ),
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        TransactionCard(most == null ? rows : rows.take(most!).toList()),
        const SizedBox(height: 8),
      ],
    );
  }
}
