import 'package:flutter/material.dart';

import '../../../core/design/row_card.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/money.dart';
import 'categories.dart';

/// Where money can be posted: a Pocket, or a Wallet without Pockets.
typedef Account = ({
  String walletId,

  /// The Pocket's key: the server id, the name only in the sample.
  String? pocket,
  String label,
  String currency,
  bool budgeted,
  int balanceMinor,
  int freeFundsMinor,
  List<BudgetView> budgets,
});

List<Account> accountsOf(MoneyView view) {
  final all = <Account>[
    for (final w in view.wallets)
      if (w.pockets.isEmpty)
        (
          walletId: w.id,
          pocket: null,
          label: '${w.institutionName} · ${w.name}',
          currency: w.currency,
          budgeted: w.budgeted,
          balanceMinor: w.balanceMinor,
          freeFundsMinor: w.freeFundsMinor,
          budgets: w.budgets,
        )
      else
        for (final p in w.pockets)
          (
            walletId: w.id,
            pocket: p.key,
            label: '${w.institutionName} · ${p.name}',
            currency: w.currency,
            budgeted: w.budgeted,
            balanceMinor: p.balanceMinor,
            freeFundsMinor: p.freeFundsMinor,
            budgets: p.budgets,
          ),
  ];
  return all;
}

/// Every Budget, each with the account's own cell or an empty one: a cell
/// may go negative (BR-03), so a Budget with no money yet still takes an
/// expense. Only a budgeted account has Budgets (INV-5, 400
/// ENVELOPE_NOT_ALLOWED); those are in the base currency (BR-11).
List<BudgetView> budgetsOn(MoneyView view, Account account) => [
  if (account.budgeted)
    for (final b in view.budgets)
      account.budgets.where((c) => c.key == b.key).firstOrNull ??
          BudgetView(
            id: b.id,
            name: b.name,
            remainingMinor: 0,
            limitMinor: 0,
            target: b.target,
            kind: b.kind,
            period: b.period,
            defaultCategoryId: b.defaultCategoryId,
          ),
];

/// Resolves to the picked account, or null.
Future<Account?> pickAccount(
  BuildContext context,
  MoneyView view,
  String title, {
  bool budgetedOnly = false,
}) {
  final l10n = AppLocalizations.of(context);
  return _sheet(context, title, [
    for (final a in accountsOf(view))
      if (!budgetedOnly || a.budgeted)
        (
          id:
              '${SemanticsIds.addAccountOption}.${a.walletId}'
              '${a.pocket == null ? '' : '.${a.pocket}'}',
          label: a.label,
          value: formatMoney(a.balanceMinor, a.currency, l10n.localeName),
          result: a,
        ),
  ]);
}

/// Resolves to (budget key, or null for Dana Bebas), or null when dismissed.
Future<({String? budget})?> pickBudget(
  BuildContext context,
  Account account, {
  List<BudgetView>? budgets,
}) {
  final l10n = AppLocalizations.of(context);
  String money(int minor) =>
      formatMoney(minor, account.currency, l10n.localeName);
  return _sheet(context, l10n.addPickBudget(account.label), [
    (
      id: '${SemanticsIds.addBudgetOption}.free',
      label: l10n.freeFunds,
      value: money(account.freeFundsMinor),
      result: (budget: null),
    ),
    for (final b in budgets ?? account.budgets)
      (
        id: '${SemanticsIds.addBudgetOption}.${b.key}',
        label: b.name,
        value: money(b.remainingMinor),
        result: (budget: b.key),
      ),
  ]);
}

/// Resolves to the picked category (a null id is "none"), or null when
/// dismissed.
Future<({String? id})?> pickCategory(
  BuildContext context,
  List<JournalCategory> categories,
) {
  final l10n = AppLocalizations.of(context);
  return _sheet(context, l10n.addPickCategory, [
    (
      id: '${SemanticsIds.addCategoryOption}.none',
      label: l10n.addNoCategory,
      value: null,
      result: (id: null),
    ),
    for (final c in categories)
      (
        id: '${SemanticsIds.addCategoryOption}.${c.code}',
        label: categoryName(l10n, c.code),
        value: null,
        result: (id: c.id),
      ),
  ]);
}

Future<T?> _sheet<T>(
  BuildContext context,
  String title,
  List<({String id, String label, String? value, T result})> options,
) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
  builder: (context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        RowCard(
          children: [
            for (final o in options)
              NavRow(
                id: o.id,
                label: o.label,
                value: o.value,
                onTap: () => Navigator.pop(context, o.result),
              ),
          ],
        ),
      ],
    ),
  ),
);
