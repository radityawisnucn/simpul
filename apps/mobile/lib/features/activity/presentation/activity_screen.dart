import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../home/presentation/home_blocks.dart';
import '../../money/data/money_mapper.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import 'account_history.dart';
import 'session_transactions.dart';

/// S47: the history, a card per day with what the day came to. In server
/// mode a Wallet can be picked: its history shows the balance after each row.
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  /// The picked Wallet's id; null is every Wallet.
  String? _account;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final server = ref.watch(serverUserProvider) != null;
    final account = server ? _account : null;
    final history = account == null
        ? null
        : ref.watch(accountHistoryProvider(account));

    // The pages after the first: the Wallet's own, or the older journals of
    // every Wallet; the sample has none.
    final state = account != null
        ? history?.value
        : server
        ? ref.watch(activityMoreProvider)
        : null;

    final rows = account == null
        ? [
            ...transactionsOf(ref, l10n),
            ...sessionTransactions(activityOf(state?.items ?? [], view), l10n),
          ]
        : [
            for (final j in history?.value?.items ?? const [])
              for (final r in activityOf([j], view))
                sessionTransactions([
                  r,
                ], l10n).single.withBalance(j.runningBalanceMinor),
          ];
    final days = <int, List<TransactionView>>{};
    for (final t in rows) {
      days.putIfAbsent(t.daysAgo, () => []).add(t);
    }

    Widget chip(String? id, String label) => Semantics(
      identifier: '${SemanticsIds.activityAccountItem}.${id ?? 'all'}',
      child: ChoiceChip(
        label: Text(label),
        selected: account == id,
        onSelected: (_) => setState(() => _account = id),
      ),
    );

    return SimpulPage(
      title: l10n.navActivity,
      children: [
        if (server && view.wallets.isNotEmpty)
          Wrap(
            spacing: 8,
            children: [
              chip(null, l10n.activityAll),
              for (final w in view.wallets)
                chip(w.id, '${w.institutionName} · ${w.name}'),
            ],
          ),
        if (history != null && history.isLoading && state == null)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (history != null && history.hasError && state == null) ...[
          Text(l10n.errorGeneric),
          Semantics(
            identifier: SemanticsIds.activityRetryButton,
            child: TextButton(
              onPressed: () => ref.invalidate(accountHistoryProvider(account!)),
              child: Text(l10n.moneyRetry),
            ),
          ),
        ],
        // A page of journals on archived accounts can come back with no row.
        if (days.isEmpty &&
            (state == null ? history == null : state.nextCursor == null))
          Text(l10n.noTransactions),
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
                    // Transfers move money, they do not add or take any;
                    // nor do corrections and what was voided.
                    days[day]!
                        .where(
                          (t) =>
                              t.counts &&
                              !t.transfer &&
                              t.currency == view.currency,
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
        if (state != null && state.moreFailed) Text(l10n.errorGeneric),
        if (state != null && state.nextCursor != null)
          Semantics(
            identifier: SemanticsIds.activityMoreButton,
            child: TextButton(
              onPressed: () => account == null
                  ? ref.read(activityMoreProvider.notifier).more()
                  : ref.read(accountHistoryProvider(account).notifier).more(),
              child: Text(l10n.activityMore),
            ),
          ),
      ],
    );
  }
}
