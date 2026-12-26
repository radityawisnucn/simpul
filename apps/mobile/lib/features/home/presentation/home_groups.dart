import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/joined_group.dart';
import '../../../core/design/row_card.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../../bills/domain/bill.dart';
import '../../bills/presentation/bills_controller.dart';
import '../../bills/presentation/bills_screen.dart' show dueLabel;
import '../../money_view/envelopes.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/money.dart';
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

/// Budgets and bills due as joined cards, one open at a time (ADR-0039).
class HomeGroups extends ConsumerStatefulWidget {
  const HomeGroups({super.key, required this.view, required this.card});

  final MoneyView view;
  final WalletView? card;

  @override
  ConsumerState<HomeGroups> createState() => _HomeGroupsState();
}

enum _Group { budgets, bills }

class _HomeGroupsState extends ConsumerState<HomeGroups> {
  _Group? _open;

  void _toggle(_Group g) => setState(() => _open = _open == g ? null : g);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = DateUtils.dateOnly(ref.watch(billsClockProvider)());
    final due = billsDueSoon(
      ref.watch(billsProvider(ref.watch(sessionUserProvider))).value?.bills ??
          const [],
      today,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (envelopesOf(widget.view).any((e) => !e.target)) _budgets(l10n),
        if (due.isNotEmpty) _bills(l10n, due, today),
      ],
    );
  }

  Widget _all(String id, String label, VoidCallback onTap) => Semantics(
    container: true,
    identifier: id,
    child: TextButton(onPressed: onTap, child: Text(label)),
  );

  Widget _budgets(AppLocalizations l10n) {
    final money = ref.watch(homeMoneyProvider).format(l10n.localeName);
    final card = widget.card;
    final rows = budgetsOn(widget.view, card);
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
    return JoinedGroup(
      id: SemanticsIds.homeBudgetsGroupButton,
      icon: Icons.pie_chart_outline,
      label: l10n.budgetsByCategory,
      corner: card?.institutionName ?? l10n.allCards,
      pill: percent == null ? null : l10n.percent(percent),
      note: rows.isEmpty
          ? l10n.homeBudgetsNoneHere
          : percent == null
          ? null
          : l10n.homeBudgetsUsed(money(limit)),
      amount: money(left),
      open: _open == _Group.budgets,
      onToggle: () => _toggle(_Group.budgets),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (rows.isEmpty)
            Text(l10n.homeBudgetsNoneHere, textAlign: TextAlign.center)
          else
            RowCard(children: [for (final b in rows) BudgetRow(b, money)]),
          _all(
            SemanticsIds.homeAllBudgetsButton,
            l10n.seeAll,
            () => context.push('/budgets'),
          ),
        ],
      ),
    );
  }

  Widget _bills(AppLocalizations l10n, List<Bill> due, DateTime today) {
    final theme = Theme.of(context);
    final home = ref.watch(homeMoneyProvider);
    // A bill in a currency without a rate shows its own amount and no total.
    final parts = [
      for (final b in due) home.of(b.amountMinor, from: b.currency),
    ];
    final total = parts.contains(null)
        ? null
        : parts.fold(0, (sum, p) => sum + p!);
    final late = due.first.nextDue.isBefore(today);
    return Semantics(
      container: true,
      identifier: SemanticsIds.homeBillsCard,
      child: JoinedGroup(
        id: SemanticsIds.homeBillsGroupButton,
        icon: Icons.receipt_long_outlined,
        label: l10n.homeBillsTitle,
        corner: l10n.homeBillsSpan(billsHorizonDays),
        pill: l10n.homeBillsCount(due.length),
        note: '${due.first.name} · ${dueLabel(l10n, due.first, today)}',
        amount: total == null
            ? null
            : formatMoney(total, home.shown, l10n.localeName),
        open: _open == _Group.bills,
        onToggle: () => _toggle(_Group.bills),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RowCard(
              children: [
                for (final (i, b) in due.indexed)
                  Semantics(
                    container: true,
                    identifier: '${SemanticsIds.homeBillsItem}.${b.id}',
                    child: IconRow(
                      icon: Icons.receipt_long_outlined,
                      amount: parts[i] == null
                          ? formatMoney(
                              b.amountMinor,
                              b.currency,
                              l10n.localeName,
                            )
                          : formatMoney(parts[i]!, home.shown, l10n.localeName),
                      children: [
                        Text(b.name, style: theme.textTheme.titleMedium),
                        Text(
                          dueLabel(l10n, b, today),
                          style: theme.textTheme.bodySmall!.copyWith(
                            color: late && b.nextDue.isBefore(today)
                                ? theme.colorScheme.error
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            _all(
              SemanticsIds.homeBillsAllButton,
              l10n.seeAll,
              () => context.push('/bills'),
            ),
          ],
        ),
      ),
    );
  }
}
