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
import 'spending_chart.dart';

enum _Kind { all, expense, income, transfer }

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
  var _kind = _Kind.all;
  var _chart = true;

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
    // shortcut: the type filters the rows already loaded, "load more" brings
    // the rest; filter on the server when long histories make that slow.
    bool shows(TransactionView t) => switch (_kind) {
      _Kind.all => true,
      _Kind.transfer => t.transfer,
      _Kind.expense => t.counts && !t.transfer && t.amountMinor < 0,
      _Kind.income => t.counts && !t.transfer && t.amountMinor > 0,
    };
    for (final t in rows.where(shows)) {
      days.putIfAbsent(t.daysAgo, () => []).add(t);
    }

    String kindName(_Kind k) => switch (k) {
      _Kind.all => l10n.activityKindAll,
      _Kind.expense => l10n.activityKindExpense,
      _Kind.income => l10n.activityKindIncome,
      _Kind.transfer => l10n.activityKindTransfer,
    };
    String walletName(WalletView w) => '${w.institutionName} · ${w.name}';
    final wallet = view.wallets.where((w) => w.id == account).firstOrNull;
    final filtered = _kind != _Kind.all || wallet != null;

    PopupMenuItem<VoidCallback> choice(
      String id,
      String label,
      bool on,
      VoidCallback pick,
    ) => PopupMenuItem(
      value: pick,
      child: Semantics(
        identifier: id,
        selected: on,
        child: Row(
          spacing: 12,
          children: [
            Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
            if (on) const Icon(Icons.check, size: 20),
          ],
        ),
      ),
    );

    Widget active(String id, String label, VoidCallback clear) => Semantics(
      identifier: id,
      child: InputChip(
        label: Text(label),
        shape: const StadiumBorder(),
        backgroundColor: theme.colorScheme.surface,
        onPressed: clear,
        onDeleted: clear,
      ),
    );

    final round = IconButton.styleFrom(
      fixedSize: const Size.square(44),
      backgroundColor: theme.colorScheme.surface,
      foregroundColor: theme.colorScheme.onSurface,
    );

    return SimpulPage(
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.navActivity,
                  style: theme.textTheme.headlineMedium,
                ),
              ),
            ),
            Semantics(
              identifier: SemanticsIds.activityChartButton,
              selected: _chart,
              child: IconButton.filled(
                icon: Icon(
                  _chart ? Icons.donut_large : Icons.donut_large_outlined,
                ),
                tooltip: l10n.activityChart,
                style: _chart
                    ? round.copyWith(
                        backgroundColor: WidgetStatePropertyAll(
                          theme.colorScheme.onSurface,
                        ),
                        foregroundColor: WidgetStatePropertyAll(
                          theme.colorScheme.surface,
                        ),
                      )
                    : round,
                onPressed: () => setState(() => _chart = !_chart),
              ),
            ),
            Semantics(
              identifier: SemanticsIds.activityFilterButton,
              child: PopupMenuButton<VoidCallback>(
                icon: Badge(
                  isLabelVisible: filtered,
                  smallSize: 8,
                  backgroundColor: theme.colorScheme.primary,
                  child: const Icon(Icons.filter_list),
                ),
                tooltip: l10n.activityFilter,
                style: round,
                position: PopupMenuPosition.under,
                color: theme.colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                onSelected: (pick) => setState(pick),
                itemBuilder: (context) => [
                  for (final k in _Kind.values)
                    choice(
                      '${SemanticsIds.activityKindItem}.${k.name}',
                      kindName(k),
                      _kind == k,
                      () => _kind = k,
                    ),
                  if (server && view.wallets.isNotEmpty) ...[
                    const PopupMenuDivider(),
                    choice(
                      '${SemanticsIds.activityAccountItem}.all',
                      l10n.activityWalletAll,
                      account == null,
                      () => _account = null,
                    ),
                    for (final w in view.wallets)
                      choice(
                        '${SemanticsIds.activityAccountItem}.${w.id}',
                        walletName(w),
                        account == w.id,
                        () => _account = w.id,
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (filtered)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 8,
              children: [
                if (_kind != _Kind.all)
                  active(
                    SemanticsIds.activityKindChip,
                    kindName(_kind),
                    () => setState(() => _kind = _Kind.all),
                  ),
                if (wallet != null)
                  active(
                    SemanticsIds.activityAccountChip,
                    walletName(wallet),
                    () => setState(() => _account = null),
                  ),
              ],
            ),
          ),
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          // The chart is of every Wallet and every type: not under a filter.
          child: _chart && !filtered
              ? const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: SpendingChart(),
                )
              : const SizedBox(width: double.infinity),
        ),
        const SizedBox(height: 16),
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
          Text(rows.isNotEmpty ? l10n.activityNoMatch : l10n.noTransactions),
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
