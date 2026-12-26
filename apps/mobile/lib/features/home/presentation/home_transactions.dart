import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:simpul_api/simpul_api.dart' show JournalListItem;

import '../../../core/design/loading.dart';
import '../../../core/design/row_card.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../activity/presentation/session_transactions.dart';
import '../../money/data/money_mapper.dart' show activityOf;
import '../../money/data/money_repository.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../report/domain/span.dart';
import 'home_blocks.dart';
import 'home_flow.dart';

/// Rows on Home; the rest is on Activity.
const homeRows = 5;

/// The newest journals of the days picked.
final spanJournalsProvider = FutureProvider.autoDispose
    .family<List<JournalListItem>, Span>((ref, span) async {
      final user = ref.watch(serverUserProvider);
      if (user != null) {
        ref.watch(serverMoneyProvider(user).select((m) => m.value));
      }
      final page = await ref
          .watch(moneyRepositoryProvider)
          .accountHistory(null, from: span.$1, to: span.$2, limit: homeRows);
      return page.items;
    }, retry: (_, _) => null);

/// The latest transactions of the period on Home, or of the days picked there
/// (ADR-0042).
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

    final span = view.periodStart == null ? null : ref.watch(homeSpanProvider);
    final picked = span == null ? null : ref.watch(spanJournalsProvider(span));
    final List<TransactionView>? rows;
    if (picked != null) {
      rows = picked.value == null
          ? null
          : sessionTransactions(activityOf(picked.value!, view), l10n);
    } else {
      // The first page is the newest: enough for the period of today.
      final now = DateTime.now();
      final start = view.periodStart;
      final days = start == null
          ? null
          : DateTime(now.year, now.month, now.day).difference(start).inDays;
      rows = [
        for (final t in all)
          if (days == null || t.daysAgo <= days) t,
      ];
    }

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
        if (rows == null && picked!.hasError && !picked.isLoading)
          SimpulCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    l10n.homeTransactionsFailed,
                    textAlign: TextAlign.center,
                  ),
                  Semantics(
                    identifier: SemanticsIds.homeTransactionsRetryButton,
                    child: TextButton(
                      onPressed: () =>
                          ref.invalidate(spanJournalsProvider(span!)),
                      child: Text(l10n.moneyRetry),
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (rows == null)
          Loading(
            key: ValueKey(span),
            onRetry: () => ref.invalidate(spanJournalsProvider(span!)),
            child: const SkeletonRows(3),
          )
        else if (rows.isEmpty)
          SimpulCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Semantics(
                identifier: SemanticsIds.homeNoTransactionsText,
                child: Text(
                  l10n.homeNoTransactionsThen,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          )
        else
          TransactionCard(rows.take(homeRows).toList()),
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
