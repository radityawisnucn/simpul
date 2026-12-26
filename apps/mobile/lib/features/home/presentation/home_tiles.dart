import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/locale_controller.dart' show localeStorageProvider;
import '../../../core/design/check_card.dart';
import '../../../core/design/joined_group.dart' show AmountText;
import '../../../core/design/notched_card.dart';
import '../../../core/design/ring_icon.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../../bills/domain/bill.dart';
import '../../bills/presentation/bills_controller.dart';
import '../../bills/presentation/bills_screen.dart' show dueLabel;
import '../../budgets/domain/goal_parts.dart';
import '../../cards/presentation/cards_controller.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/money.dart';
import '../../wallet/presentation/wallet_screen.dart' show memberViewProvider;
import '../../wealth/domain/asset.dart';
import '../../wealth/presentation/wealth_controller.dart';
import 'home_blocks.dart';
import 'home_money.dart';

/// Days ahead that Home shows bills for (FR-REC-04).
const billsHorizonDays = 7;

/// The expenses due within a week or already late, soonest first. Income and
/// paused items are not bills to pay.
List<Bill> billsDueSoon(List<Bill> bills, DateTime today) {
  final edge = DateTime(today.year, today.month, today.day + billsHorizonDays);
  return [
    for (final b in bills)
      if (b.active && b.kind == BillKind.expense && !b.nextDue.isAfter(edge)) b,
  ]..sort((a, b) => a.nextDue.compareTo(b.nextDue));
}

/// The spending Budgets of [card], or of every Wallet when it is null. On one
/// card a Budget shows what that card holds of it, against its whole limit.
List<BudgetView> budgetsOn(MoneyView view, WalletView? card) {
  final all = envelopesOf(view).where((e) => !e.target);
  if (card == null) {
    return [
      for (final e in all)
        BudgetView(
          id: e.key,
          name: e.name,
          remainingMinor: e.remainingMinor,
          limitMinor: e.limitMinor,
          unfunded: e.cells.isEmpty,
          icon: e.icon,
        ),
    ];
  }
  final held = <String, int>{};
  for (final b in [
    ...card.budgets,
    for (final p in card.pockets) ...p.budgets,
  ]) {
    held.update(
      b.key,
      (sum) => sum + b.remainingMinor,
      ifAbsent: () => b.remainingMinor,
    );
  }
  return [
    for (final e in all)
      if (held[e.key] case final left?)
        BudgetView(
          id: e.key,
          name: e.name,
          remainingMinor: left,
          limitMinor: e.limitMinor,
          icon: e.icon,
        ),
  ];
}

/// What a tile on Home can show (ADR-0042).
enum HomeTile { budgets, bills, goals, investments, cards }

/// The tiles picked, in the user's order, kept on the device.
class HomeTilePick extends Notifier<List<HomeTile>> {
  static const most = 4;
  static const _key = 'home_tiles';
  var _touched = false;

  @override
  List<HomeTile> build() {
    _load();
    return const [HomeTile.budgets, HomeTile.bills];
  }

  Future<void> _load() async {
    try {
      final saved = await ref.read(localeStorageProvider).read(key: _key);
      if (saved == null || _touched || !ref.mounted) return;
      final byName = HomeTile.values.asNameMap();
      state = {for (final name in saved.split(',')) ?byName[name]}.toList();
    } on Object {
      // Unreadable storage: the first two.
    }
  }

  Future<void> toggle(HomeTile tile) => _keep(
    state.contains(tile)
        ? [
            for (final t in state)
              if (t != tile) t,
          ]
        : [...state, tile],
  );

  /// Puts the tile at [from] at place [to] of the row without it.
  Future<void> move(int from, int to) {
    final next = [...state];
    next.insert(to, next.removeAt(from));
    return _keep(next);
  }

  Future<void> _keep(List<HomeTile> tiles) async {
    _touched = true;
    state = tiles;
    try {
      await ref
          .read(localeStorageProvider)
          .write(key: _key, value: state.map((t) => t.name).join(','));
    } on Object {
      // The pick still holds for this session.
    }
  }
}

final homeTilePickProvider = NotifierProvider<HomeTilePick, List<HomeTile>>(
  HomeTilePick.new,
);

String _tileName(AppLocalizations l10n, HomeTile t) => switch (t) {
  HomeTile.budgets => l10n.budgetsByCategory,
  HomeTile.bills => l10n.homeBillsTitle,
  HomeTile.goals => l10n.targetsTitle,
  HomeTile.investments => l10n.kindsInvestments,
  HomeTile.cards => l10n.moreCards,
};

/// On the tile itself there is room for one word.
String _shortName(AppLocalizations l10n, HomeTile t) => switch (t) {
  HomeTile.budgets => l10n.homeTileBudgets,
  HomeTile.cards => l10n.homeTileCards,
  _ => _tileName(l10n, t),
};

/// The tiles side by side, two to a screen, and a dashed plus to pick others.
class HomeTiles extends ConsumerWidget {
  const HomeTiles({super.key, required this.view, required this.card});

  final MoneyView view;

  /// The active Wallet, null for all of them.
  final WalletView? card;

  static const _plus = 48.0;
  static const _gap = 10.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final picked = ref.watch(homeTilePickProvider);
    return LayoutBuilder(
      builder: (context, box) {
        final width = math.max(
          120.0,
          (box.maxWidth - 32 - _plus - 2 * _gap) / 2,
        );
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _gap,
              children: [
                for (final t in picked)
                  SizedBox(
                    width: width,
                    child: switch (t) {
                      HomeTile.budgets => _BudgetsTile(view: view, card: card),
                      HomeTile.bills => const _BillsTile(),
                      HomeTile.goals => _GoalsTile(view: view),
                      HomeTile.investments => const _InvestmentsTile(),
                      HomeTile.cards => const _CardsTile(),
                    },
                  ),
                Semantics(
                  identifier: SemanticsIds.homeTilesAddButton,
                  button: true,
                  label: l10n.homeTilesPick,
                  child: CustomPaint(
                    foregroundPainter: DashedPainter(
                      colors.outline,
                      radius: 24,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => showSimpulSheet<void>(
                        context,
                        (_) => const _PickSheet(),
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: picked.isEmpty ? box.maxWidth - 32 : _plus,
                          minHeight: 120,
                        ),
                        child: const Icon(Icons.add, size: 22),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PickSheet extends ConsumerWidget {
  const _PickSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final picked = ref.watch(homeTilePickProvider);
    final pick = ref.read(homeTilePickProvider.notifier);
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.homeTilesCloseButton,
        onClose: () => Navigator.pop(context),
        middle: Text(l10n.homeTilesPick, style: theme.textTheme.titleMedium),
      ),
      children: [
        Text(
          l10n.homeTilesMost(HomeTilePick.most),
          style: theme.textTheme.bodyMedium!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        if (picked.isNotEmpty)
          SimpulCard(
            // Not ReorderableListView: that one makes a row one thing to a
            // screen reader, and here it is two, a handle and a box.
            child: ReorderableList(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: picked.length,
              // The index counts the row that is still in its old place.
              onReorder: (from, to) => pick.move(from, to > from ? to - 1 : to),
              proxyDecorator: (child, _, _) => Material(
                color: theme.colorScheme.secondaryContainer,
                child: child,
              ),
              itemBuilder: (context, i) => Row(
                key: ValueKey(picked[i]),
                children: [
                  ReorderableDragStartListener(
                    index: i,
                    child: Semantics(
                      container: true,
                      identifier:
                          '${SemanticsIds.homeTilesHandle}.${picked[i].name}',
                      label: l10n.homeTilesMove(_tileName(l10n, picked[i])),
                      onIncrease: i == 0 ? null : () => pick.move(i, i - 1),
                      onDecrease: i == picked.length - 1
                          ? null
                          : () => pick.move(i, i + 1),
                      child: const SizedBox.square(
                        dimension: 48,
                        child: Icon(Icons.drag_indicator, size: 22),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Semantics(
                      identifier:
                          '${SemanticsIds.homeTilesItem}.${picked[i].name}',
                      child: CheckboxListTile(
                        contentPadding: const EdgeInsetsDirectional.only(
                          end: 16,
                        ),
                        title: Text(_tileName(l10n, picked[i])),
                        value: true,
                        onChanged: (_) => pick.toggle(picked[i]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        if (picked.length < HomeTile.values.length)
          CheckCard(
            rows: [
              for (final t in HomeTile.values)
                if (!picked.contains(t))
                  (
                    id: '${SemanticsIds.homeTilesItem}.${t.name}',
                    label: _tileName(l10n, t),
                    on: false,
                    onTap: picked.length < HomeTilePick.most
                        ? () => pick.toggle(t)
                        : null,
                  ),
            ],
          ),
      ],
    );
  }
}

/// One plain card: what it is, a figure, and a line about it.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.tile,
    required this.icon,
    required this.note,
    required this.onTap,
    this.amount,
    this.ring,
    this.alert = false,
  });

  final HomeTile tile;
  final IconData icon;

  /// Null while it is not known.
  final String? amount;
  final String note;
  final double? ring;

  /// Something is late or over.
  final bool alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: MergeSemantics(
        child: Semantics(
          identifier: '${SemanticsIds.homeTile}.${tile.name}',
          button: true,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      SizedBox.square(
                        dimension: 40,
                        child: FittedBox(
                          child: RingIcon(icon, value: ring, alert: alert),
                        ),
                      ),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            _shortName(l10n, tile),
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Spacer(),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AmountText(
                      amount ?? '…',
                      style: theme.textTheme.titleLarge!.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    note,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: alert ? colors.error : colors.onSurfaceVariant,
                    ),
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

/// The list behind a tile, with a way to its page.
Future<void> _showList(
  BuildContext context, {
  required String closeId,
  required String allId,
  required String title,
  required String path,
  required Widget Function(BuildContext, WidgetRef) list,
}) {
  final router = GoRouter.of(context);
  return showSimpulSheet<void>(
    context,
    (context) => SheetBody(
      header: SheetHeader(
        closeId: closeId,
        onClose: () => Navigator.pop(context),
        middle: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
      children: [
        Consumer(builder: (context, ref, _) => list(context, ref)),
        const SizedBox(height: 8),
        Semantics(
          container: true,
          identifier: allId,
          child: TextButton(
            onPressed: () {
              Navigator.pop(context);
              router.push(path);
            },
            child: Text(AppLocalizations.of(context).seeAll),
          ),
        ),
      ],
    ),
  );
}

class _BudgetsTile extends ConsumerWidget {
  const _BudgetsTile({required this.view, required this.card});

  final MoneyView view;
  final WalletView? card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final money = ref.watch(homeMoneyProvider).format(l10n.localeName);
    final rows = budgetsOn(view, card);
    final left = rows.fold(0, (sum, b) => sum + b.remainingMinor);
    // Without a limit there is nothing to have used a part of.
    final limited = rows.where((b) => b.limitMinor > 0);
    final limit = limited.fold(0, (sum, b) => sum + b.limitMinor);
    final used = limited.fold(
      0,
      (sum, b) => b.unfunded ? sum : sum + b.limitMinor - b.remainingMinor,
    );
    final percent = limit <= 0
        ? null
        : ((used < 0 ? 0 : used) * 100 + limit ~/ 2) ~/ limit;
    final place = card?.institutionName ?? l10n.allCards;
    return _Tile(
      tile: HomeTile.budgets,
      icon: Icons.pie_chart_outline,
      ring: percent == null ? null : percent / 100,
      alert: left < 0,
      amount: money(left),
      note: rows.isEmpty
          ? l10n.homeBudgetsNoneHere
          : percent == null
          ? place
          : l10n.homeBudgetsUsedOn(l10n.percent(percent), place),
      onTap: rows.isEmpty
          ? () => context.push('/budgets')
          : () => _showList(
              context,
              closeId: SemanticsIds.homeBudgetsCloseButton,
              allId: SemanticsIds.homeAllBudgetsButton,
              title: l10n.budgetsByCategory,
              path: '/budgets',
              list: (context, ref) => RowCard(
                children: [for (final b in rows) BudgetRow(b, money)],
              ),
            ),
    );
  }
}

class _BillsTile extends ConsumerWidget {
  const _BillsTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final home = ref.watch(homeMoneyProvider);
    final today = DateUtils.dateOnly(ref.watch(billsClockProvider)());
    final bills = ref.watch(billsProvider(ref.watch(sessionUserProvider)));
    final known = bills.value;
    if (known == null) {
      // Not "none due": that is not known yet.
      return _Tile(
        tile: HomeTile.bills,
        icon: Icons.receipt_long_outlined,
        amount: bills.hasError ? '-' : null,
        note: bills.hasError ? l10n.billsLoadFailed : '',
        onTap: () => context.push('/bills'),
      );
    }
    final due = billsDueSoon(known.bills, today);
    // A bill in a currency without a rate shows its own amount and no total.
    final parts = [
      for (final b in due) home.of(b.amountMinor, from: b.currency),
    ];
    final total = parts.contains(null)
        ? null
        : parts.fold(0, (sum, p) => sum + p!);
    final late = due.isNotEmpty && due.first.nextDue.isBefore(today);
    return _Tile(
      tile: HomeTile.bills,
      icon: Icons.receipt_long_outlined,
      alert: late,
      amount: total == null
          ? l10n.homeBillsCount(due.length)
          : formatMoney(total, home.shown, l10n.localeName),
      note: due.isEmpty
          ? l10n.homeBillsNone(billsHorizonDays)
          : '${due.first.name} · ${dueLabel(l10n, due.first, today)}',
      onTap: due.isEmpty
          ? () => context.push('/bills')
          : () => _showList(
              context,
              closeId: SemanticsIds.homeBillsCloseButton,
              allId: SemanticsIds.homeBillsAllButton,
              title: l10n.homeBillsDue(billsHorizonDays),
              path: '/bills',
              list: (context, ref) => _BillRows(due, parts, today),
            ),
    );
  }
}

class _BillRows extends ConsumerWidget {
  const _BillRows(this.due, this.parts, this.today);

  final List<Bill> due;

  /// Each amount in the shown currency; null without a rate.
  final List<int?> parts;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final shown = ref.watch(homeMoneyProvider).shown;
    return RowCard(
      children: [
        for (final (i, b) in due.indexed)
          Semantics(
            container: true,
            identifier: '${SemanticsIds.homeBillsItem}.${b.id}',
            child: IconRow(
              icon: Icons.receipt_long_outlined,
              amount: formatMoney(
                parts[i] ?? b.amountMinor,
                parts[i] == null ? b.currency : shown,
                l10n.localeName,
              ),
              children: [
                Text(b.name, style: theme.textTheme.titleMedium),
                Text(
                  dueLabel(l10n, b, today),
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: b.nextDue.isBefore(today)
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _GoalsTile extends ConsumerWidget {
  const _GoalsTile({required this.view});

  final MoneyView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final money = ref.watch(homeMoneyProvider).format(l10n.localeName);
    final goals = envelopesOf(view).where((e) => e.target).toList();
    final saved = goals.fold(0, (sum, g) => sum + g.coveredMinor);
    final all = goals.fold(0, (sum, g) => sum + g.limitMinor);
    return _Tile(
      tile: HomeTile.goals,
      icon: Icons.flag_outlined,
      ring: all <= 0 ? null : saved / all,
      amount: money(saved),
      note: all <= 0 ? l10n.homeGoalsNone : l10n.targetOf(money(all)),
      onTap: () => context.go('/goals'),
    );
  }
}

class _InvestmentsTile extends ConsumerWidget {
  const _InvestmentsTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(
      wealthSummaryProvider(ref.watch(shownCurrencyProvider)),
    );
    final s = summary.value;
    final held =
        ref
            .watch(assetsProvider(ref.watch(sessionUserProvider)))
            .value
            ?.where((a) => a.klass != AssetClass.debt)
            .length ??
        0;
    return _Tile(
      tile: HomeTile.investments,
      icon: Icons.show_chart,
      amount: s == null
          ? (summary.hasError ? '-' : null)
          : formatMoney(s.investmentsMinor, s.currency, l10n.localeName),
      note: summary.hasError && s == null
          ? l10n.wealthSummaryFailed
          : l10n.walletAssetsCount(held),
      onTap: () => context.go('/wallet/assets'),
    );
  }
}

class _CardsTile extends ConsumerWidget {
  const _CardsTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(cardsProvider);
    final cards = async.value?.cards;
    return _Tile(
      tile: HomeTile.cards,
      icon: Icons.card_membership,
      amount: cards == null
          ? (async.hasError ? '-' : null)
          : l10n.walletGroupCards(cards.length),
      note: cards == null
          ? (async.hasError ? l10n.cardsLoadFailed : '')
          : cards.isEmpty
          ? l10n.cardsEmptyTitle
          : cards.take(3).map((c) => c.name).join(', '),
      // Straight to the codes: this is for the till.
      onTap: () {
        ref.read(memberViewProvider.notifier).show(true);
        context.go('/wallet');
      },
    );
  }
}
