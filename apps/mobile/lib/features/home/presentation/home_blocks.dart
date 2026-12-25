import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/money.dart';
import 'bills_due_card.dart';

/// Everything under the hero.
class HomeBlocks extends StatelessWidget {
  const HomeBlocks({super.key, required this.view});

  final MoneyView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String money(int minor) =>
        formatMoney(minor, view.currency, l10n.localeName);

    Widget title(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.titleMedium),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SimpulCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _Flow(
                      label: l10n.spent,
                      amount: money(view.spentMinor),
                      part: view.spentMinor,
                      whole: view.incomeMinor,
                      of: l10n.ofIncome,
                    ),
                  ),
                  const VerticalDivider(width: 24),
                  Expanded(
                    child: _Flow(
                      label: l10n.incomeThisMonth,
                      amount: money(view.incomeMinor),
                      part: view.incomeMinor,
                      whole: view.plannedIncomeMinor,
                      of: l10n.ofPlan,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (view.foreignExcludedCount > 0 || view.approximated)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Semantics(
              identifier: SemanticsIds.homeFlowNoteText,
              child: Text(
                [
                  if (view.foreignExcludedCount > 0)
                    l10n.fxFlowExcluded(view.foreignExcludedCount),
                  if (view.approximated) l10n.fxFlowApproximated,
                ].join(' '),
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        if (view.budgets.isNotEmpty) ...[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              title(l10n.budgetsByCategory),
              Semantics(
                identifier: SemanticsIds.homeAllBudgetsButton,
                child: TextButton(
                  onPressed: () => context.push('/budgets'),
                  child: Text(l10n.seeAll),
                ),
              ),
            ],
          ),
          SimpulCard(
            child: Column(
              children: [
                for (final (i, b) in view.budgets.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  BudgetRow(b, money),
                ],
              ],
            ),
          ),
        ],
        const BillsDueCard(),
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
              title(l10n.recentTransactions),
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

Color tileColor(BuildContext context, int index) {
  final colors = Theme.of(context).brightness == Brightness.dark
      ? const [WarnaDark.tileAmethyst, WarnaDark.tileLangit, WarnaDark.tilePlum]
      : const [Warna.tileAmethyst, Warna.tileLangit, Warna.tilePlum];
  return colors[index % colors.length];
}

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

class _Bar extends StatelessWidget {
  const _Bar(this.value, {this.color});

  final double value;
  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LinearProgressIndicator(
      value: value.clamp(0, 1),
      minHeight: 6,
      borderRadius: BorderRadius.circular(3),
      color: color,
      backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
    ),
  );
}

class _Flow extends StatelessWidget {
  const _Flow({
    required this.label,
    required this.amount,
    required this.part,
    required this.whole,
    required this.of,
  });

  final String label;
  final String amount;
  final int part;
  final int whole;
  final String of;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Rounded half up in integers; nothing to compare with reads as 0%.
    final percent = whole <= 0 ? 0 : (part * 100 + whole ~/ 2) ~/ whole;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(label, style: _muted(context)),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(amount, style: Theme.of(context).textTheme.titleLarge),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 2,
          children: [
            HomeChip(l10n.percent(percent)),
            Text(of, style: _muted(context)),
          ],
        ),
        // Bars line up when one label wraps and the other does not.
        const Spacer(),
        _Bar(percent / 100),
      ],
    );
  }
}

/// Icon tile, text column and amount.
class IconRow extends StatelessWidget {
  const IconRow({
    super.key,
    required this.icon,
    required this.color,
    required this.amount,
    required this.children,
  });

  final IconData icon;
  final Color color;
  final String amount;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: Row(
      spacing: 12,
      children: [
        ExcludeSemantics(
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
        ),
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
                color: tileColor(context, i),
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

/// Icons of the preset budgets, in both languages; others get a tag.
const _budgetIcons = {
  'makan': Icons.restaurant,
  'food': Icons.restaurant,
  'transport': Icons.directions_car_outlined,
  'hiburan': Icons.smart_display_outlined,
  'entertainment': Icons.smart_display_outlined,
  'internet': Icons.wifi,
};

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
    final icon = _budgetIcons[budget.name.toLowerCase()] ?? Icons.sell_outlined;
    final over = !budget.target && left < 0;
    // A goal fills with what is saved, a limit with what is used.
    final done = budget.target
        ? left
        : budget.unfunded
        ? 0
        : limit - left;
    // One colour per icon, in the order of the list.
    final color = tileColor(
      context,
      _budgetIcons.values.toSet().toList().indexOf(icon),
    );
    return IconRow(
      icon: icon,
      color: color,
      amount: money(left),
      children: [
        Text(budget.name, style: theme.textTheme.titleMedium),
        // A cell in a second Pocket holds no share of the limit (the first
        // cell carries it): it shows only what it holds.
        if (over || limit != 0)
          _Bar(
            over ? 1 : (limit < 0 ? 0 : done / limit),
            color: over ? theme.colorScheme.onSurface : color,
          ),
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
