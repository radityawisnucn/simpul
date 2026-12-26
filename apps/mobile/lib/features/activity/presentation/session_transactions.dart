import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';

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
          ActivityKind.allocation => (
            r.note ?? l10n.activityAllocation,
            detail(r.from!),
          ),
          ActivityKind.adjustment => (
            r.note ?? l10n.activityAdjustment,
            detail((r.from ?? r.to)!),
          ),
          ActivityKind.openingBalance => (
            r.note ?? l10n.activityOpening,
            detail(r.to!),
          ),
          ActivityKind.assetSale => (
            r.note == null ? l10n.activitySaleBare : l10n.activitySale(r.note!),
            detail(r.to!),
          ),
          ActivityKind.reversal => (
            l10n.activityReversal,
            detail((r.from ?? r.to)!),
          ),
          ActivityKind.transferCurrencies => (
            l10n.transferTitle(r.from!.account, r.to!.account),
            l10n.transferFxDetail(
              formatMoney(r.amountMinor, r.currency, l10n.localeName),
              formatMoney(r.amountInMinor!, r.currencyIn!, l10n.localeName),
            ),
          ),
        };
        final was = r.originalAmountMinor;
        return TransactionView(
          title: title,
          detail: [
            info,
            if (r.voided) l10n.activityVoided,
            if (was != null)
              l10n.activityWas(formatMoney(was, r.currency, l10n.localeName)),
          ].join(' · '),
          // One side only (expense, adjustment, a reversal of income) leaves.
          amountMinor: r.from != null && r.to == null
              ? -r.amountMinor
              : r.amountMinor,
          daysAgo: today.difference(DateTime(at.year, at.month, at.day)).inDays,
          currency: r.currency,
          transfer: r.from != null && r.to != null,
          budget: r.from?.place.budget ?? r.to?.place.budget,
          journalId: r.journalId,
          counts:
              !r.voided &&
              (r.kind == ActivityKind.income || r.kind == ActivityKind.expense),
        );
      }(),
  ];
}

/// The rows Home, Activity and a Budget show: the server's journals in
/// server mode, the in-memory list otherwise.
List<TransactionView> transactionsOf(WidgetRef ref, AppLocalizations l10n) {
  final view = ref.watch(moneyViewProvider);
  return ref.watch(serverUserProvider) == null
      ? view.transactions
      : sessionTransactions(view.activity, l10n);
}
