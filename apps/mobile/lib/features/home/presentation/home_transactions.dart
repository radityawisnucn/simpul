import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/loading.dart';
import '../../../core/design/row_card.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../activity/presentation/account_history.dart';
import '../../activity/presentation/day_groups.dart';
import '../../activity/presentation/session_transactions.dart';
import '../../money/data/money_mapper.dart' show activityOf;
import '../../money_view/money_view_provider.dart';

/// Home starts with the days of two weeks or this many rows, whichever ends
/// first, and grows by as many rows on the way down.
const homeRecentDays = 14;
const homeRecentRows = historyPage;

/// Where Home ends: what is older is for Activity.
const homeMostRows = 3 * homeRecentRows;

/// The newest transactions of the card picked above, a card per day as on
/// Activity. The days picked in the filter do not change them.
class HomeTransactions extends ConsumerStatefulWidget {
  const HomeTransactions({super.key, required this.account});

  /// Null is every Wallet.
  final String? account;

  @override
  ConsumerState<HomeTransactions> createState() => _HomeTransactionsState();
}

class _HomeTransactionsState extends ConsumerState<HomeTransactions> {
  var _shown = homeRecentRows;
  ScrollPosition? _scroll;

  HistoryQuery get _query =>
      (account: widget.account, type: null, search: '', named: '', span: null);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scroll = Scrollable.maybeOf(context)?.position;
    if (scroll == _scroll) return;
    _scroll?.removeListener(_scrolled);
    _scroll = scroll?..addListener(_scrolled);
  }

  @override
  void didUpdateWidget(HomeTransactions old) {
    super.didUpdateWidget(old);
    if (old.account != widget.account) _shown = homeRecentRows;
  }

  @override
  void dispose() {
    _scroll?.removeListener(_scrolled);
    super.dispose();
  }

  /// Near the end of the page: the next rows, asked for if they are not here.
  void _scrolled() {
    final scroll = _scroll!;
    if (scroll.pixels <= 0 || scroll.extentAfter > 240) return;
    if (_shown >= homeMostRows || ref.read(serverUserProvider) == null) return;
    final state = ref.read(accountHistoryProvider(_query)).value;
    if (state == null || state.moreFailed) return;
    // The rows asked for before are not here yet.
    if (_shown > homeRecentRows &&
        state.items.length < _shown &&
        state.nextCursor != null) {
      return;
    }
    // Everything there is shows already.
    if (_shown > homeRecentRows &&
        state.items.length <= _shown &&
        state.nextCursor == null) {
      return;
    }
    setState(() => _shown += homeRecentRows);
    _fill();
  }

  void _fill() {
    final state = ref.read(accountHistoryProvider(_query)).value;
    if (state != null &&
        state.items.length < _shown &&
        state.nextCursor != null) {
      ref.read(accountHistoryProvider(_query).notifier).more();
    }
  }

  @override
  Widget build(BuildContext context) {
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

    final server = ref.watch(serverUserProvider) != null;
    final history = server ? ref.watch(accountHistoryProvider(_query)) : null;
    final state = history?.value;
    final older = _shown > homeRecentRows;
    final known = !server
        ? all
        : sessionTransactions(activityOf(state?.items ?? const [], view), l10n);
    final rows = older
        ? known
        : [
            for (final t in known)
              if (t.daysAgo < homeRecentDays) t,
          ];
    final first = history != null && state == null;
    final failed = first
        ? history.hasError && !history.isLoading
        : state?.moreFailed ?? false;
    final more = older && state?.nextCursor != null && known.length < _shown;
    final past =
        _shown >= homeMostRows &&
        !more &&
        (known.length > _shown || state?.nextCursor != null);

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
        if (rows.isEmpty && !first)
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
          DayGroups(
            rows,
            currency: view.currency,
            most: _shown,
            arriving: older,
            partial: state?.nextCursor != null && rows.length == known.length,
          ),
        if (failed) ...[
          Text(l10n.homeTransactionsFailed, textAlign: TextAlign.center),
          Semantics(
            identifier: SemanticsIds.homeTransactionsRetryButton,
            child: TextButton(
              onPressed: first
                  ? () => ref.invalidate(accountHistoryProvider(_query))
                  : _fill,
              child: Text(l10n.moneyRetry),
            ),
          ),
        ] else if (first)
          Loading(
            onRetry: () => ref.invalidate(accountHistoryProvider(_query)),
            child: const SkeletonRows(3),
          )
        else if (more)
          // Asks again after a reload swallowed the question, or the list
          // would wait for a page that never comes.
          NextPage(key: ValueKey(_shown), onShow: _fill)
        else if (past)
          Semantics(
            identifier: SemanticsIds.homeMoreTransactionsButton,
            child: TextButton(
              onPressed: () => context.go('/activity'),
              child: Text(l10n.homeMoreTransactions),
            ),
          ),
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
