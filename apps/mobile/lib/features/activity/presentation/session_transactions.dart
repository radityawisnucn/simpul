import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';

export '../../money_view/money_view_provider.dart'
    show ActivityKind, ActivityRecord, ActivitySide;

/// [records] as rows, newest first, labelled in [l10n].
List<TransactionView> sessionTransactions(
  List<ActivityRecord> records,
  AppLocalizations l10n,
) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  String cell(ActivitySide s) =>
      s.budgeted ? s.budget ?? l10n.freeFunds : s.account;
  String detail(ActivitySide s) =>
      s.budgeted ? '${s.account} · ${cell(s)}' : s.account;

  return [
    for (final r in records.reversed)
      () {
        final at = r.occurredAt.toLocal();
        final (title, info) = switch (r.kind) {
          ActivityKind.expense => (r.note ?? cell(r.from!), detail(r.from!)),
          ActivityKind.income => (r.note ?? l10n.addIncome, detail(r.to!)),
          ActivityKind.transferBudgets => (
            l10n.transferTitle(cell(r.from!), cell(r.to!)),
            l10n.transferNotSpent,
          ),
          ActivityKind.transferAccounts => (
            l10n.transferTitle(r.from!.account, r.to!.account),
            l10n.transferNotSpent,
          ),
        };
        return TransactionView(
          title: title,
          detail: info,
          amountMinor: r.kind == ActivityKind.expense
              ? -r.amountMinor
              : r.amountMinor,
          daysAgo: today.difference(DateTime(at.year, at.month, at.day)).inDays,
          currency: r.currency,
          transfer: r.from != null && r.to != null,
          budget: r.from?.place.budget ?? r.to?.place.budget,
        );
      }(),
  ];
}

/// The rows Home, Activity and a Budget show: what the server accepted this
/// session in server mode (D-75 decision 5), the in-memory list otherwise.
List<TransactionView> transactionsOf(WidgetRef ref, AppLocalizations l10n) =>
    ref.watch(serverUserProvider) == null
    ? ref.watch(moneyViewProvider).transactions
    : sessionTransactions(ref.watch(sessionActivityProvider), l10n);

/// Home's Spent and Income in server mode, until the budget engine
/// (TKT-14): this session's expenses and incomes in [currency]; transfers
/// move money without spending or earning it (D-75 decision 7).
({int spentMinor, int incomeMinor}) sessionFlows(
  List<ActivityRecord> records,
  String currency,
) {
  var spent = 0;
  var income = 0;
  for (final r in records.where((r) => r.currency == currency)) {
    switch (r.kind) {
      case ActivityKind.expense:
        spent += r.amountMinor;
      case ActivityKind.income:
        income += r.amountMinor;
      case ActivityKind.transferBudgets || ActivityKind.transferAccounts:
        break;
    }
  }
  return (spentMinor: spent, incomeMinor: income);
}
