import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/simpul_page.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../home/presentation/home_blocks.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import 'session_transactions.dart';

/// S47: the history, a card per day with what the day came to.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final days = <int, List<TransactionView>>{};
    for (final t in transactionsOf(ref, l10n)) {
      days.putIfAbsent(t.daysAgo, () => []).add(t);
    }

    return SimpulPage(
      title: l10n.navActivity,
      children: [
        if (days.isEmpty) Text(l10n.noTransactions),
        for (final day in days.keys.toList()..sort()) ...[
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
                    // Transfers move money, they do not add or take any.
                    days[day]!
                        .where(
                          (t) => !t.transfer && t.currency == view.currency,
                        )
                        .fold(0, (sum, t) => sum + t.amountMinor),
                    view.currency,
                    l10n.localeName,
                  ),
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          TransactionCard(days[day]!),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
