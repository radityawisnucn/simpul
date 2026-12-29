import 'package:flutter/material.dart';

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
  const DayGroups(this.rows, {super.key, required this.currency});

  final List<TransactionView> rows;

  /// The one the days are added up in.
  final String currency;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (day, rows) in byDay(rows))
        DayGroup(day, rows, currency: currency),
    ],
  );
}

/// One day of [DayGroups]; [day] counts back from today.
class DayGroup extends StatelessWidget {
  const DayGroup(this.day, this.rows, {super.key, required this.currency});

  final int day;
  final List<TransactionView> rows;
  final String currency;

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
        TransactionCard(rows),
        const SizedBox(height: 8),
      ],
    );
  }
}
