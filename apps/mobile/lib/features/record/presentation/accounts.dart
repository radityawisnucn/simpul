import 'package:flutter/material.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/wallet_card.dart';
import '../../wealth/domain/money_kind.dart';
import '../../wealth/presentation/kind_menu.dart' show kindLabel;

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

/// One choice of a [PickPanel].
typedef PickOption<T> = ({
  String id,
  String label,

  /// Under the label beside a [leading], else at the end of the row.
  String? value,
  Widget? leading,

  /// Choices of one group stand together; null has none.
  String? group,
  T result,
});

/// Where money can be posted, by kind of Wallet as on the Wallet tab
/// (ADR-0059). [idOf] names a choice.
List<PickOption<Account>> accountOptions(
  AppLocalizations l10n,
  MoneyView view, {
  bool budgetedOnly = false,
  String Function(Account)? idOf,
}) => [
  for (final kind in MoneyKind.values.where((k) => k.isWallet))
    for (final a in accountsOf(view))
      if ((!budgetedOnly || a.budgeted) &&
          kind ==
              kindOfWallet(view.wallets.firstWhere((w) => w.id == a.walletId)))
        (
          id:
              idOf?.call(a) ??
              '${SemanticsIds.addAccountOption}.${a.walletId}'
                  '${a.pocket == null ? '' : '.${a.pocket}'}',
          label: a.label,
          value:
              '${l10n.transferBalance} '
              '${formatMoney(a.balanceMinor, a.currency, l10n.localeName)}',
          leading: accountSwatch(view, a),
          group: kindLabel(l10n, kind),
          result: a,
        ),
];

/// The card of the Wallet [a] sits in, in small.
Widget accountSwatch(MoneyView view, Account a) {
  final w = view.wallets.firstWhere((w) => w.id == a.walletId);
  return WalletSwatch(
    institutionFor(w.institutionCode),
    design: w.design,
    color: w.color,
  );
}

/// The Budgets of [account]: those with money first, goals apart (ADR-0065). A
/// null key is Dana Bebas.
List<PickOption<({String? budget})>> budgetOptions(
  AppLocalizations l10n,
  Account account, {
  List<BudgetView>? budgets,
}) {
  String money(int minor) =>
      formatMoney(minor, account.currency, l10n.localeName);
  final all = budgets ?? account.budgets;
  return [
    (
      id: '${SemanticsIds.addBudgetOption}.free',
      label: l10n.freeFunds,
      value: money(account.freeFundsMinor),
      leading: null,
      group: null,
      result: (budget: null),
    ),
    for (final b in [
      // An overspent one is in use here too.
      ...all.where((b) => !b.target && b.remainingMinor != 0),
      ...all.where((b) => !b.target && b.remainingMinor == 0),
      ...all.where((b) => b.target),
    ])
      (
        id: '${SemanticsIds.addBudgetOption}.${b.key}',
        label: b.name,
        value: money(b.remainingMinor),
        leading: null,
        group: b.target ? l10n.targetsTitle : null,
        result: (budget: b.key),
      ),
  ];
}
