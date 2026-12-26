import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/budget_icons.dart';
import '../../../core/design/ring_icon.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../budgets/domain/goal_parts.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/money.dart';
import 'home_groups.dart';

/// The joined cards and the transactions. [card] is the active Wallet, null
/// for all of them.
class HomeBlocks extends StatelessWidget {
  const HomeBlocks({super.key, required this.view, required this.card});

  final MoneyView view;
  final WalletView? card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 14),
        HomeGroups(view: view, card: card),
        if (view.transactions.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: _NoTransactions(),
          )
        else ...[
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
          TransactionCard(view.transactions.take(3).toList()),
        ],
      ],
    );
  }
}

TextStyle _muted(BuildContext context) => Theme.of(context).textTheme.bodySmall!
    .copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);

/// The small label pill of the mockups.
class HomeChip extends StatelessWidget {
  const HomeChip(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? WarnaDark.chip : Warna.chip,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium!.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Icon tile, text column and amount.
class IconRow extends StatelessWidget {
  const IconRow({
    super.key,
    required this.icon,
    required this.amount,
    required this.children,
    this.ring,
    this.alert = false,
  });

  final IconData icon;

  /// Progress drawn around the icon; see [RingIcon].
  final double? ring;
  final bool alert;
  final String amount;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: Row(
      spacing: 12,
      children: [
        RingIcon(icon, value: ring, alert: alert),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: children,
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 120),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(amount, style: Theme.of(context).textTheme.titleMedium),
          ),
        ),
      ],
    ),
  );
}

/// [amountMinor] with its sign; a plus marks money in.
String signedMoney(int amountMinor, String currency, String locale) =>
    '${amountMinor > 0 ? '+' : ''}'
    '${formatMoney(amountMinor, currency, locale)}';

class TransactionCard extends StatelessWidget {
  const TransactionCard(this.transactions, {super.key});

  final List<TransactionView> transactions;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context).localeName;
    final theme = Theme.of(context);
    return SimpulCard(
      child: Column(
        children: [
          for (final (i, t) in transactions.indexed) ...[
            if (i > 0) const Divider(height: 1),
            _Tappable(
              t,
              IconRow(
                icon: t.transfer
                    ? Icons.swap_horiz
                    : t.amountMinor < 0
                    ? Icons.north_east
                    : Icons.south_west,
                amount: t.transfer
                    ? formatMoney(t.amountMinor, t.currency, locale)
                    : signedMoney(t.amountMinor, t.currency, locale),
                children: [
                  Text(t.title, style: theme.textTheme.titleMedium),
                  Text(t.detail, style: _muted(context)),
                  if (t.balanceMinor != null)
                    Text(
                      AppLocalizations.of(context).activityBalance(
                        formatMoney(t.balanceMinor!, t.currency, locale),
                      ),
                      style: _muted(context),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A row that opens its journal when the server has one.
class _Tappable extends StatelessWidget {
  const _Tappable(this.t, this.row);

  final TransactionView t;
  final Widget row;

  @override
  Widget build(BuildContext context) {
    final id = t.journalId;
    if (id == null) return row;
    return Semantics(
      container: true,
      identifier: '${SemanticsIds.activityJournalItem}.$id',
      child: InkWell(onTap: () => context.push('/journal/$id'), child: row),
    );
  }
}

class BudgetRow extends StatelessWidget {
  const BudgetRow(this.budget, this.money, {super.key});

  final BudgetView budget;
  final String Function(int minor) money;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final left = budget.remainingMinor;
    final limit = budget.limitMinor;
    final icon = budgetIconKey(budget.icon, budget.name);
    final over = !budget.target && left < 0;
    // A goal fills with what is saved, a limit with what is used.
    final done = budget.target
        ? coverOf(left, budget.parts)
        : budget.unfunded
        ? 0
        : limit - left;
    return IconRow(
      icon: budgetIcons[icon]!,
      // A cell in a second Pocket holds no share of the limit (the first
      // cell carries it): it shows only what it holds.
      ring: over || limit != 0
          ? (over ? 1 : (limit < 0 ? 0 : done / limit))
          : null,
      alert: over,
      amount: money(left),
      children: [
        Text(budget.name, style: theme.textTheme.titleMedium),
        if (over)
          HomeChip(l10n.budgetOverLimit(money(-left)))
        else if (limit != 0)
          Text(
            budget.target
                ? l10n.budgetTarget(money(limit))
                : l10n.budgetLeftOf(money(limit)),
            style: _muted(context),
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
            Text(l10n.recordFirstHint, style: _muted(context)),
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
