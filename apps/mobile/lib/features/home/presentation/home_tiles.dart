import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/locale_controller.dart' show localeStorageProvider;
import '../../../core/design/fit_line.dart';
import '../../../core/design/joined_group.dart' show AmountText;
import '../../../core/design/motion.dart';
import '../../../core/design/notched_card.dart';
import '../../../core/design/ring_icon.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../../bills/domain/bill.dart';
import '../../bills/presentation/bills_controller.dart';
import '../../bills/presentation/bill_sheets.dart' show dueLabel;
import '../../budgets/domain/goal_parts.dart';
import '../../cards/presentation/cards_controller.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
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

  Future<void> keep(List<HomeTile> tiles) async {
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
  HomeTile.budgets => l10n.homeTileBudgets,
  HomeTile.bills => l10n.homeBillsTitle,
  HomeTile.goals => l10n.targetsTitle,
  HomeTile.investments => l10n.kindsInvestments,
  HomeTile.cards => l10n.moreCards,
};

IconData _tileIcon(HomeTile t) => switch (t) {
  HomeTile.budgets => Icons.pie_chart_outline,
  HomeTile.bills => Icons.receipt_long_outlined,
  HomeTile.goals => Icons.flag_outlined,
  HomeTile.investments => Icons.show_chart,
  HomeTile.cards => Icons.card_membership,
};

/// On the tile itself there is room for one word.
String _shortName(AppLocalizations l10n, HomeTile t) => switch (t) {
  HomeTile.cards => l10n.homeTileCards,
  _ => _tileName(l10n, t),
};

/// The tiles side by side, two to a screen, and a dashed plus to pick others.
/// It changes while the sheet that picks them is open: what is added grows in,
/// what is taken off shrinks away, and the rest slides over (ADR-0071).
class HomeTiles extends ConsumerStatefulWidget {
  const HomeTiles({
    super.key,
    required this.view,
    required this.card,
    required this.onPicking,
  });

  final MoneyView view;

  /// The active Wallet, null for all of them.
  final WalletView? card;

  /// The sheet opens or has closed: the page brings the row in sight.
  final Future<void> Function(bool picking) onPicking;

  @override
  ConsumerState<HomeTiles> createState() => _HomeTilesState();
}

class _HomeTilesState extends ConsumerState<HomeTiles> {
  static const _plus = 48.0;
  static const _gap = 10.0;

  final _scroll = ScrollController();
  var _picking = false;

  /// How wide a tile is with its gap.
  var _step = 0.0;
  var _coming = const <HomeTile>{};
  var _going = const <HomeTile>{};

  /// The tiles with the ones in [_going] still in their old places.
  var _row = const <HomeTile>[];

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    _picking = true;
    widget.onPicking(true).ignore();
    await showSimpulSheet<void>(
      context,
      (_) => const _PickSheet(),
      clear: true,
    );
    if (!mounted) return;
    _picking = false;
    await widget.onPicking(false);
  }

  void _changed(List<HomeTile>? before, List<HomeTile> after) {
    if (!_picking || before == null) return;
    final old = _going.isEmpty ? before : _row;
    final row = [...after];
    for (final (i, t) in old.indexed) {
      if (after.contains(t)) continue;
      row.insert(i == 0 ? 0 : row.indexOf(old[i - 1]) + 1, t);
    }
    final still = MediaQuery.disableAnimationsOf(context);
    final added = after.where((t) => !before.contains(t)).firstOrNull;
    setState(() {
      _row = row;
      _coming = still ? const {} : {..._coming, ?added};
      _going = still ? const {} : row.toSet().difference(after.toSet());
    });
    // The new one may be past the edge of the screen.
    if (added == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!still) await Future<void>.delayed(motionTime);
      if (!mounted || !_scroll.hasClients) return;
      final to = (after.indexOf(added) * _step - _step).clamp(
        0.0,
        _scroll.position.maxScrollExtent,
      );
      if (still) {
        _scroll.jumpTo(to);
      } else {
        _scroll
            .animateTo(to, duration: motionTime, curve: motionCurve)
            .ignore();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final HomeTiles(:view, :card) = widget;
    final picked = ref.watch(homeTilePickProvider);
    ref.listen(homeTilePickProvider, _changed);
    final tiles = _going.isEmpty ? picked : _row;
    final scaler = MediaQuery.textScalerOf(context);
    final figure = theme.textTheme.titleLarge!;
    // As high as a tile, so the last one to go takes no height with it.
    final height =
        88 +
        scaler.scale(32) +
        (scaler.scale(figure.fontSize!) * figure.height!).ceilToDouble();
    return LayoutBuilder(
      builder: (context, box) {
        final width = math.max(
          120.0,
          (box.maxWidth - 32 - _plus - 2 * _gap) / 2,
        );
        _step = width + _gap;
        return SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final t in tiles)
                  _Slot(
                    key: ValueKey(t),
                    grows: _coming.contains(t),
                    gone: _going.contains(t),
                    onGone: () => setState(() {
                      _going = {..._going}..remove(t);
                      _coming = {..._coming}..remove(t);
                    }),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: _gap),
                      child: SizedBox(
                        width: width,
                        child: switch (t) {
                          HomeTile.budgets => _BudgetsTile(
                            view: view,
                            card: card,
                          ),
                          HomeTile.bills => const _BillsTile(),
                          HomeTile.goals => _GoalsTile(view: view),
                          HomeTile.investments => const _InvestmentsTile(),
                          HomeTile.cards => const _CardsTile(),
                        },
                      ),
                    ),
                  ),
                Semantics(
                  identifier: SemanticsIds.homeTilesAddButton,
                  button: true,
                  label: l10n.homeTilesPick,
                  child: PressScale(
                    child: CustomPaint(
                      foregroundPainter: DashedPainter(
                        theme.colorScheme.outline,
                        radius: 24,
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: _pick,
                        child: AnimatedContainer(
                          duration: motionOf(context),
                          curve: motionCurve,
                          constraints: BoxConstraints(
                            // Beside one tile it takes the rest of the row.
                            minWidth: switch (picked.length) {
                              0 => box.maxWidth - 32,
                              1 => box.maxWidth - 32 - width - _gap,
                              _ => _plus,
                            },
                            minHeight: height,
                          ),
                          child: const Icon(Icons.add, size: 22),
                        ),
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

/// The place of one tile: opens or closes sideways while the tile fades.
class _Slot extends StatelessWidget {
  const _Slot({
    super.key,
    required this.grows,
    required this.gone,
    required this.onGone,
    required this.child,
  });

  final bool grows;
  final bool gone;
  final VoidCallback onGone;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: grows ? 0.0 : 1.0, end: gone ? 0.0 : 1.0),
    duration: motionOf(context),
    curve: motionCurve,
    onEnd: gone ? onGone : null,
    builder: (context, t, child) => ClipRect(
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: t,
        child: Opacity(opacity: t, child: child),
      ),
    ),
    child: child,
  );
}

/// Every tile with its icon, a switch and a handle. A row stays where it is
/// when it is switched; the ones on Home come first when the sheet opens.
class _PickSheet extends ConsumerStatefulWidget {
  const _PickSheet();

  @override
  ConsumerState<_PickSheet> createState() => _PickSheetState();
}

class _PickSheetState extends ConsumerState<_PickSheet> {
  late final _order = {
    ...ref.read(homeTilePickProvider),
    ...HomeTile.values,
  }.toList();

  void _keep(Set<HomeTile> on) => ref.read(homeTilePickProvider.notifier).keep([
    ..._order.where(on.contains),
  ]);

  void _move(Set<HomeTile> on, int from, int to) {
    setState(() => _order.insert(to, _order.removeAt(from)));
    _keep(on);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final on = ref.watch(homeTilePickProvider).toSet();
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
        SimpulCard(
          // Not ReorderableListView: that one makes a row one thing to a
          // screen reader, and here it is two, a switch and a handle.
          child: ReorderableList(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _order.length,
            // The index counts the row that is still in its old place.
            onReorder: (from, to) => _move(on, from, to > from ? to - 1 : to),
            proxyDecorator: (child, _, _) => Material(
              color: theme.colorScheme.secondaryContainer,
              child: child,
            ),
            itemBuilder: (context, i) {
              final t = _order[i];
              final full = on.length >= HomeTilePick.most && !on.contains(t);
              return Row(
                key: ValueKey(t),
                children: [
                  Expanded(
                    child: Semantics(
                      identifier: '${SemanticsIds.homeTilesItem}.${t.name}',
                      child: SwitchListTile(
                        contentPadding: const EdgeInsetsDirectional.only(
                          start: 12,
                        ),
                        secondary: RingIcon(_tileIcon(t)),
                        title: Text(
                          _tileName(l10n, t),
                          style: theme.textTheme.titleMedium,
                        ),
                        value: on.contains(t),
                        onChanged: full
                            ? null
                            : (yes) => _keep(
                                yes ? {...on, t} : ({...on}..remove(t)),
                              ),
                      ),
                    ),
                  ),
                  ReorderableDragStartListener(
                    index: i,
                    child: Semantics(
                      container: true,
                      identifier: '${SemanticsIds.homeTilesHandle}.${t.name}',
                      label: l10n.homeTilesMove(_tileName(l10n, t)),
                      onIncrease: i == 0 ? null : () => _move(on, i, i - 1),
                      onDecrease: i == _order.length - 1
                          ? null
                          : () => _move(on, i, i + 1),
                      child: SizedBox.square(
                        dimension: 48,
                        child: Icon(
                          Icons.drag_handle,
                          size: 22,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// One plain card: what it is, a figure, and a line about it.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.tile,
    required this.note,
    required this.onTap,
    this.amount,
    this.ring,
    this.alert = false,
  });

  final HomeTile tile;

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
    return PressScale(
      child: Material(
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
                            child: RingIcon(
                              _tileIcon(tile),
                              value: ring,
                              alert: alert,
                            ),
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
                    FitLine(
                      style: theme.textTheme.titleLarge!,
                      child: AmountText(
                        amount ?? '…',
                        smooth: true,
                        style: theme.textTheme.titleLarge!.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Room for both lines, so a longer amount in it moves nothing.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: MediaQuery.textScalerOf(context).scale(32),
                      ),
                      child: Text(
                        note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: alert ? colors.error : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What each spending Budget still holds, on [card] or on every Wallet, with a
/// way to each and to all of them.
Future<void> showBudgetsSheet(BuildContext context, WalletView? card) {
  final router = GoRouter.of(context);
  return showSimpulSheet<void>(context, (context) {
    final l10n = AppLocalizations.of(context);
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.homeBudgetsCloseButton,
        onClose: () => Navigator.pop(context),
        middle: Text(
          card == null
              ? l10n.homeTileBudgets
              : l10n.homeBudgetsIn(card.institutionName),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      children: [
        Consumer(
          builder: (context, ref, _) {
            final money = ref.watch(homeMoneyProvider).format(l10n.localeName);
            return RowCard(
              children: [
                for (final b in budgetsOn(ref.watch(moneyViewProvider), card))
                  MergeSemantics(
                    child: Semantics(
                      identifier: '${SemanticsIds.homeBudgetItem}.${b.id}',
                      button: true,
                      child: PressScale(
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(context);
                            router.go('/budgets/${Uri.encodeComponent(b.id!)}');
                          },
                          child: BudgetRow(b, money),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Semantics(
          container: true,
          identifier: SemanticsIds.homeAllBudgetsButton,
          child: TextButton(
            onPressed: () {
              Navigator.pop(context);
              router.push('/budgets');
            },
            child: Text(l10n.seeAll),
          ),
        ),
      ],
    );
  });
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
      ring: percent == null ? null : percent / 100,
      alert: left < 0,
      amount: money(left),
      note: rows.isEmpty
          ? l10n.homeBudgetsNoneHere
          : percent == null
          ? place
          : card == null
          ? l10n.homeBudgetsUsed(l10n.percent(percent))
          : l10n.homeBudgetsUsedOn(l10n.percent(percent), place),
      onTap: rows.isEmpty
          ? () => context.push('/budgets')
          : () => showBudgetsSheet(context, card),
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
      alert: late,
      amount: total == null
          ? l10n.homeBillsCount(due.length)
          : formatMoney(total, home.shown, l10n.localeName),
      note: due.isEmpty
          ? l10n.homeBillsNone(billsHorizonDays)
          : '${due.first.name} · ${dueLabel(l10n, due.first, today)}',
      onTap: () => context.push('/bills'),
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
      ring: all <= 0 ? null : saved / all,
      amount: money(saved),
      note: all <= 0 ? l10n.homeGoalsNone : l10n.targetOf(money(all)),
      onTap: () => context.go('/goals'),
    );
  }
}

class _InvestmentsTile extends ConsumerStatefulWidget {
  const _InvestmentsTile();

  @override
  ConsumerState<_InvestmentsTile> createState() => _InvestmentsTileState();
}

class _InvestmentsTileState extends ConsumerState<_InvestmentsTile>
    with KeepsSummary {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = watchSummary();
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
