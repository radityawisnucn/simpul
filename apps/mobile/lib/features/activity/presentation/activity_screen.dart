import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:simpul_api/simpul_api.dart' show JournalListItem;

import '../../../core/design/loading.dart';
import '../../../core/design/motion.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/select_field.dart' show MenuRow, menuShape;
import '../../../core/design/sheet.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../home/presentation/active_card.dart' show WalletRow;
import '../../home/presentation/home_flow.dart' show pickSpan;
import '../../money/data/money_mapper.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/categories.dart';
import '../../report/domain/span.dart';
import 'account_history.dart';
import 'activity_period.dart';
import 'day_groups.dart';
import 'session_transactions.dart';
import 'spending_chart.dart';

/// S47: the history, a card per day with what the day came to, under a chart of
/// the month or a search. Which Wallet and which type is one row of filters for
/// all of it (ADR-0044); a Wallet's history shows the balance after each row.
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  final _text = TextEditingController();
  Timer? _typing;

  /// The picked Wallet's id; null is every Wallet.
  String? _account;
  var _kind = FlowKind.all;

  /// The search takes the chart's place.
  var _searching = false;
  var _search = '';

  @override
  void dispose() {
    _typing?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _toggleSearch() => setState(() {
    _searching = !_searching;
    _typing?.cancel();
    _text.clear();
    _search = '';
  });

  /// Asks once the typing pauses, not on every letter.
  void _typed(String text) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _search = text.trim());
    });
  }

  /// The categories whose name holds [text]: the server knows only codes
  /// (ADR-0048).
  List<String> _codesNamed(String text, AppLocalizations l10n) {
    final user = ref.watch(serverUserProvider);
    if (user == null) return const [];
    // Read as the field opens, so the first search already has them.
    final all = ref.watch(categoriesProvider(user)).value ?? const [];
    if (text.isEmpty) return const [];
    return [
      for (final c in all)
        if (categoryName(
          l10n,
          c.code,
        ).toLowerCase().contains(text.toLowerCase()))
          c.code,
    ];
  }

  /// Null is every day.
  static Span? _spanOf(ActivityPeriod period, Span? custom) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    Span last(int days) =>
        (DateTime(now.year, now.month, now.day - days + 1), today);
    return switch (period) {
      ActivityPeriod.all => null,
      ActivityPeriod.month => monthSpan(now.year, now.month),
      ActivityPeriod.week => last(7),
      ActivityPeriod.twoWeeks => last(14),
      ActivityPeriod.thirtyDays => last(30),
      ActivityPeriod.quarter => (
        DateTime(now.year, now.month - 3, now.day + 1),
        today,
      ),
      ActivityPeriod.custom => custom,
    };
  }

  Future<void> _pickPeriod(ActivityPeriod p, Span? shown) async {
    final pick = ref.read(activityPeriodProvider.notifier).pick;
    if (p != ActivityPeriod.custom) return pick(p);
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    final days = await pickSpan(
      context,
      current: shown ?? (DateTime(now.year, now.month), today),
      last: today,
    );
    if (days != null && mounted) pick(p, days);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final server = ref.watch(serverUserProvider) != null;
    final account = server ? _account : null;
    final (period, custom) = ref.watch(activityPeriodProvider);
    final span = server ? _spanOf(period, custom) : null;
    final HistoryQuery query = (
      account: account,
      // A transfer is three types to the server: those are picked here.
      type: switch (_kind) {
        FlowKind.expense => 'EXPENSE',
        FlowKind.income => 'INCOME',
        _ => null,
      },
      search: _search,
      named: _searching ? _codesNamed(_search, l10n).join(',') : '',
      span: span,
    );
    // Without a filter the newest page is already here.
    final asks =
        server &&
        (account != null ||
            query.type != null ||
            span != null ||
            _search.isNotEmpty);
    final history = asks ? ref.watch(accountHistoryProvider(query)) : null;
    final state = asks
        ? history!.value
        : server
        ? ref.watch(activityMoreProvider)
        : null;

    final rows = asks
        ? [
            for (final j in state?.items ?? const <JournalListItem>[])
              for (final r in activityOf([j], view))
                sessionTransactions([
                  r,
                ], l10n).single.withBalance(j.runningBalanceMinor),
          ]
        : [
            ...transactionsOf(ref, l10n),
            ...sessionTransactions(activityOf(state?.items ?? [], view), l10n),
          ];
    bool shows(TransactionView t) =>
        switch (_kind) {
          FlowKind.all => true,
          FlowKind.transfer => t.transfer,
          FlowKind.expense => t.counts && !t.transfer && t.amountMinor < 0,
          FlowKind.income => t.counts && !t.transfer && t.amountMinor > 0,
        } &&
        // The server searched its own; the sample has none.
        (server ||
            '${t.title} ${t.detail}'.toLowerCase().contains(
              _search.toLowerCase(),
            ));
    final shown = rows.where(shows).toList();

    String kindName(FlowKind k) => switch (k) {
      FlowKind.all => l10n.activityKindAll,
      FlowKind.expense => l10n.activityKindExpense,
      FlowKind.income => l10n.activityKindIncome,
      FlowKind.transfer => l10n.activityKindTransfer,
    };
    String periodName(ActivityPeriod p) => switch (p) {
      ActivityPeriod.all => l10n.activityPeriodAll,
      ActivityPeriod.month => l10n.periodMonth,
      ActivityPeriod.week => l10n.periodWeek,
      ActivityPeriod.twoWeeks => l10n.periodTwoWeeks,
      ActivityPeriod.thirtyDays => l10n.periodThirtyDays,
      ActivityPeriod.quarter => l10n.periodQuarter,
      ActivityPeriod.custom => l10n.periodCustom,
    };
    // Days picked by hand are named by their dates.
    final String? when;
    if (period == ActivityPeriod.custom && span != null) {
      final day = DateFormat.MMMd(l10n.localeName);
      when = '${day.format(span.$1)} – ${day.format(span.$2)}';
    } else {
      // The chart names this month itself.
      when = span == null || period == ActivityPeriod.month
          ? null
          : periodName(period);
    }
    final wallet = view.wallets.where((w) => w.id == account).firstOrNull;

    Future<void> pickWallet() async {
      final picked = await showSimpulSheet<(String?,)>(
        context,
        (_) => _WalletSheet(view: view, account: account),
      );
      if (picked != null && mounted) setState(() => _account = picked.$1);
    }

    /// One filter; dark while it narrows something.
    // 36 high on screen, 44 to the finger.
    Widget pill(String label, {required bool on}) => Container(
      constraints: const BoxConstraints(minHeight: 36),
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: on ? theme.colorScheme.onSurface : theme.colorScheme.surface,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium!.copyWith(
              color: on
                  ? theme.colorScheme.surface
                  : theme.colorScheme.onSurface,
            ),
          ),
          Icon(
            Icons.expand_more,
            size: 18,
            color: on ? theme.colorScheme.surface : theme.colorScheme.onSurface,
          ),
        ],
      ),
    );

    final head = [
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
            child: IconButton.filled(
              // What a tap brings.
              icon: Icon(_searching ? Icons.donut_large : Icons.search),
              tooltip: _searching
                  ? l10n.activityChart
                  : l10n.activitySearchOpen,
              style: IconButton.styleFrom(
                fixedSize: const Size.square(44),
                backgroundColor: theme.colorScheme.surface,
                foregroundColor: theme.colorScheme.onSurface,
              ),
              onPressed: _toggleSearch,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      if (_searching) ...[
        Semantics(
          identifier: SemanticsIds.activitySearchInput,
          child: TextField(
            controller: _text,
            autofocus: true,
            maxLength: 140,
            textInputAction: TextInputAction.search,
            onChanged: _typed,
            decoration: InputDecoration(
              hintText: l10n.activitySearchHint,
              counterText: '',
              prefixIcon: const Icon(Icons.search),
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
      // Scrolls rather than wraps: two rows of pills would touch.
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          spacing: 8,
          children: [
            if (server && view.wallets.isNotEmpty)
              MergeSemantics(
                child: Semantics(
                  identifier: SemanticsIds.activityAccountButton,
                  button: true,
                  hint: l10n.activityWalletPick,
                  child: PressScale(
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: pickWallet,
                      child: pill(
                        wallet == null
                            ? l10n.activityWalletAll
                            : '${wallet.institutionName} · ${wallet.name}',
                        on: wallet != null,
                      ),
                    ),
                  ),
                ),
              ),
            Semantics(
              identifier: SemanticsIds.activityFilterButton,
              child: PressScale(
                child: PopupMenuButton<FlowKind>(
                  popUpAnimationStyle: menuMotionOf(context),
                  tooltip: l10n.activityFilter,
                  position: PopupMenuPosition.under,
                  color: theme.colorScheme.surface,
                  shape: menuShape,
                  borderRadius: BorderRadius.circular(22),
                  onSelected: (k) => setState(() => _kind = k),
                  itemBuilder: (context) => [
                    for (final k in FlowKind.values)
                      PopupMenuItem(
                        value: k,
                        child: MenuRow(
                          id: '${SemanticsIds.activityKindItem}.${k.name}',
                          label: kindName(k),
                          selected: k == _kind,
                        ),
                      ),
                  ],
                  child: pill(kindName(_kind), on: _kind != FlowKind.all),
                ),
              ),
            ),
            // The sample is this month only.
            if (server)
              Semantics(
                identifier: SemanticsIds.activityPeriodButton,
                child: PressScale(
                  child: PopupMenuButton<ActivityPeriod>(
                    popUpAnimationStyle: menuMotionOf(context),
                    tooltip: l10n.homePeriodPick,
                    position: PopupMenuPosition.under,
                    color: theme.colorScheme.surface,
                    shape: menuShape,
                    borderRadius: BorderRadius.circular(22),
                    onSelected: (p) => _pickPeriod(p, span),
                    itemBuilder: (context) => [
                      for (final p in ActivityPeriod.values)
                        PopupMenuItem(
                          value: p,
                          child: MenuRow(
                            id: '${SemanticsIds.activityPeriodItem}.${p.name}',
                            label: periodName(p),
                            selected: p == period,
                          ),
                        ),
                    ],
                    child: pill(
                      period == ActivityPeriod.all
                          ? l10n.activityPeriod
                          : when ?? periodName(period),
                      on: period != ActivityPeriod.all,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      SmoothSize(
        child: _searching
            ? const SizedBox(width: double.infinity)
            : Padding(
                padding: const EdgeInsets.only(top: 16),
                child: SpendingChart(
                  // The part picked in one ring is not in another.
                  key: ValueKey((account, _kind, span)),
                  account: account,
                  kind: _kind,
                  onKind: (k) => setState(() => _kind = k),
                  span: span,
                  when: when,
                  folds: true,
                ),
              ),
      ),
      const SizedBox(height: 16),
      if (history != null && history.isLoading && state == null)
        Loading(
          key: ValueKey(query),
          onRetry: () => ref.invalidate(accountHistoryProvider(query)),
          child: const SkeletonRows(5),
        ),
      if (history != null && history.hasError && state == null) ...[
        Text(l10n.errorGeneric),
        Semantics(
          identifier: SemanticsIds.activityRetryButton,
          child: TextButton(
            onPressed: () => ref.invalidate(accountHistoryProvider(query)),
            child: Text(l10n.moneyRetry),
          ),
        ),
      ],
      // A page of journals on archived accounts can come back with no row.
      if (shown.isEmpty &&
          (state == null ? history == null : state.nextCursor == null))
        Text(
          rows.isNotEmpty ||
                  _kind != FlowKind.all ||
                  span != null ||
                  _search.isNotEmpty
              ? l10n.activityNoMatch
              : l10n.noTransactions,
        ),
    ];
    final days = byDay(shown);
    void more() => asks
        ? ref.read(accountHistoryProvider(query).notifier).more()
        : ref.read(activityMoreProvider.notifier).more();
    final cursor = state?.nextCursor;

    // Not a SimpulPage: only the days near the screen are built, so years of
    // history scroll as easily as a week.
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: SimpulPage.maxWidth),
            child: CustomScrollView(
              // The next page is asked for about a screen ahead.
              cacheExtent: 900,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: head,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    0,
                    20,
                    MediaQuery.paddingOf(context).bottom + 32,
                  ),
                  sliver: SliverList.builder(
                    itemCount: days.length + (cursor == null ? 0 : 1),
                    itemBuilder: (context, i) {
                      if (i < days.length) {
                        final (day, rows) = days[i];
                        return DayGroup(
                          key: ValueKey(day),
                          day,
                          rows,
                          currency: view.currency,
                        );
                      }
                      if (!state!.moreFailed) {
                        return _NextPage(onShow: more);
                      }
                      return Column(
                        children: [
                          Text(l10n.errorGeneric),
                          Semantics(
                            identifier: SemanticsIds.activityMoreButton,
                            child: TextButton(
                              onPressed: more,
                              child: Text(l10n.moneyRetry),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The end of what is loaded: coming near it asks for the page after it. It
/// asks on every rebuild too, so a page without a row to show, or a reload,
/// goes on by itself; asking twice for one page does nothing.
class _NextPage extends StatefulWidget {
  const _NextPage({required this.onShow});

  final VoidCallback onShow;

  @override
  State<_NextPage> createState() => _NextPageState();
}

class _NextPageState extends State<_NextPage> {
  @override
  void initState() {
    super.initState();
    _ask();
  }

  @override
  void didUpdateWidget(_NextPage old) {
    super.didUpdateWidget(old);
    _ask();
  }

  void _ask() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) widget.onShow();
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Loading(onRetry: widget.onShow, child: const SkeletonRows(4)),
  );
}

/// Every Wallet with its card and balance. Pops with the pick in a record,
/// because "all of them" is null.
class _WalletSheet extends StatelessWidget {
  const _WalletSheet({required this.view, required this.account});

  final MoneyView view;
  final String? account;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget row(String id, WalletView? w) => MergeSemantics(
      child: Semantics(
        identifier: '${SemanticsIds.activityAccountItem}.$id',
        button: true,
        selected: w?.id == account,
        child: InkWell(
          onTap: () => Navigator.pop<(String?,)>(context, (w?.id,)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: WalletRow(
              view: view,
              wallet: w,
              trailing: SizedBox(
                width: 20,
                child: w?.id == account
                    ? const Icon(Icons.check, size: 20)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.activityAccountCloseButton,
        onClose: () => Navigator.pop(context),
        middle: Text(
          l10n.activityWalletPick,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      children: [
        RowCard(
          children: [
            row('all', null),
            for (final w in view.wallets) row(w.id, w),
          ],
        ),
      ],
    );
  }
}
