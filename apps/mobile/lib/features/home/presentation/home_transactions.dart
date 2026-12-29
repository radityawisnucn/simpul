import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:simpul_api/simpul_api.dart' show JournalListItem;

import '../../../core/design/row_card.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../activity/presentation/day_groups.dart';
import '../../activity/presentation/session_transactions.dart';
import '../../money/data/money_mapper.dart' show activityOf;
import '../../money/data/money_repository.dart';
import '../../money_view/money_view_provider.dart';
import '../../report/domain/span.dart';

/// Days of transactions on Home, today included; the rest is on Activity.
const homeRecentDays = 7;

/// The journals of those days, for when the newest page does not reach back
/// that far.
/// shortcut: one page of 100; page on when a week holds more.
final recentJournalsProvider = FutureProvider.autoDispose
    .family<List<JournalListItem>, Span>((ref, span) async {
      final user = ref.watch(serverUserProvider);
      if (user != null) {
        ref.watch(serverMoneyProvider(user).select((m) => m.value));
      }
      final page = await ref
          .watch(moneyRepositoryProvider)
          .accountHistory(null, from: span.$1, to: span.$2, limit: 100);
      return page.items;
    }, retry: (_, _) => null);

/// The transactions of the last seven days, a card per day as on Activity.
/// They stay the last seven days whatever the filter above counts.
class HomeTransactions extends ConsumerWidget {
  const HomeTransactions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final all = transactionsOf(ref, l10n);
    if (all.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 12),
        child: _NoTransactions(),
      );
    }

    final now = DateTime.now();
    final span = (
      DateTime(now.year, now.month, now.day - homeRecentDays + 1),
      DateTime(now.year, now.month, now.day),
    );
    final short =
        view.activityCursor != null &&
        all.every((t) => t.daysAgo < homeRecentDays);
    final asked = short ? ref.watch(recentJournalsProvider(span)) : null;
    // What is here already shows while the older days load.
    final rows = asked?.value == null
        ? [
            for (final t in all)
              if (t.daysAgo < homeRecentDays) t,
          ]
        : sessionTransactions(activityOf(asked!.value!, view), l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Wraps: large text pushes the link to its own line.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.recentTransactions,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
            Semantics(
              identifier: SemanticsIds.homeAllTransactionsButton,
              child: TextButton(
                onPressed: () => context.go('/activity'),
                child: Text(l10n.seeAll),
              ),
            ),
          ],
        ),
        if (rows.isEmpty)
          SimpulCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Semantics(
                identifier: SemanticsIds.homeNoTransactionsText,
                child: Text(
                  l10n.homeNoTransactionsThen(homeRecentDays),
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          )
        else
          DayGroups(rows, currency: view.currency),
        if (asked != null && asked.hasError && !asked.isLoading) ...[
          Text(l10n.homeTransactionsFailed, textAlign: TextAlign.center),
          Semantics(
            identifier: SemanticsIds.homeTransactionsRetryButton,
            child: TextButton(
              onPressed: () => ref.invalidate(recentJournalsProvider(span)),
              child: Text(l10n.moneyRetry),
            ),
          ),
        ],
      ],
    );
  }
}

/// S20: the first thing to do when nothing is recorded yet.
class _NoTransactions extends StatelessWidget {
  const _NoTransactions();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return SimpulCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(
              l10n.noTransactions,
              style: text.titleLarge!.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            Text(l10n.recordFirst, style: text.titleLarge),
            Text(
              l10n.recordFirstHint,
              style: text.bodySmall!.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            Semantics(
              identifier: SemanticsIds.homeRecordButton,
              child: FilledButton(
                onPressed: () => context.push('/add'),
                child: Text(l10n.navAdd),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
