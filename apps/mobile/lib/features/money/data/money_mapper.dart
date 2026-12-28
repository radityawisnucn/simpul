import 'package:simpul_api/simpul_api.dart';

import '../../fx/data/fx_repository.dart';
import '../../money_view/activity_record.dart';
import '../../money_view/journal.dart';
import '../../money_view/money_view.dart';
import '../../setup/presentation/card_art.dart' show unsetCardColor;

/// Maps the account and Budget lists into what the screens show.
///
/// [cells] holds the cells of each Pocket, and of each Wallet without
/// Pockets, by account id: the list endpoints carry none. [current] and
/// [summary] fill Home's period figures; without them those stay unset.
MoneyView moneyViewOf({
  required AccountList accounts,
  required EnvelopeList envelopes,
  required Map<String, Iterable<AccountCell>> cells,
  CurrentBudget? current,
  ReportSummary? summary,
}) {
  final freeFunds = envelopes.items.where((e) => e.isSystem).firstOrNull;
  final budgets = {
    for (final e in envelopes.items)
      if (!e.isSystem && !e.isArchived) e.id: e,
  };
  // A Budget's limit belongs to the Budget, not to one account: the first
  // cell carries it so that summing the cells (BR-26) gives it once.
  final limitTaken = <String>{};

  int free(String accountId) => (cells[accountId] ?? const <AccountCell>[])
      .where((c) => c.envelopeId == freeFunds?.id)
      .fold(0, (sum, c) => sum + c.balance.amountMinor);

  List<BudgetView> budgetsOf(String accountId) => [
    for (final e in budgets.values)
      for (final c in cells[accountId] ?? const <AccountCell>[])
        if (c.envelopeId == e.id)
          _budget(e, c.balance.amountMinor, limitTaken.add(e.id)),
  ];

  PocketView pocket(Account p) => PocketView(
    id: p.id,
    name: p.name,
    balanceMinor: p.balance.amountMinor,
    freeFundsMinor: free(p.id),
    budgets: budgetsOf(p.id),
  );

  final wallets = [
    for (final group in accounts.groups)
      for (final a in group.accounts)
        if (!a.isArchived)
          () {
            final pockets = [
              for (final p in a.pockets ?? const <Account>[])
                if (!p.isArchived) p,
            ];
            return WalletView(
              id: a.id,
              institutionCode: a.institutionCode ?? '',
              institutionName: a.institutionName,
              name: a.name,
              currency: a.currency.name,
              budgeted: a.isBudgeted,
              design: a.cardDesign,
              color: a.color == unsetCardColor ? null : a.color,
              balanceMinor: a.balance.amountMinor,
              // A Wallet with Pockets holds nothing of its own (INV-9).
              freeFundsMinor: pockets.isEmpty ? free(a.id) : 0,
              budgets: pockets.isEmpty ? budgetsOf(a.id) : const [],
              pockets: [for (final p in pockets) pocket(p)],
            );
          }(),
  ];

  return MoneyView(
    currency: envelopes.total.currency.name,
    wallets: wallets,
    budgets: _withEmpty(
      _perBudget([
        for (final w in wallets) ...[
          ...w.budgets,
          for (final p in w.pockets) ...p.budgets,
        ],
      ]),
      budgets.values,
    ),
    freeFundsMinor: freeFunds?.total.amountMinor ?? 0,
    freeFundsId: freeFunds?.id,
    spentMinor: summary?.periodOutflowMinor ?? 0,
    budgetSpent: {
      for (final e in current?.envelopes ?? const <BudgetEnvelope>[])
        e.id: e.spentMinor,
    },
    incomeMinor: summary?.periodInflowMinor ?? 0,
    plannedIncomeMinor:
        (summary?.periodInflowMinor ?? 0) +
        (current?.projection.incomeDueMinor ?? 0),
    safePerDayMinor: current?.safeToSpendPerDayMinor,
    fx: accounts.fx == null
        ? null
        : fxStampOf(
            accounts.fx!.rate,
            accounts.fx!.rateDate,
            accounts.fx!.stale,
          ),
    convertedTotalMinor: accounts.grandTotal?.amountMinor,
    foreignExcludedCount: summary?.excludedJournalCount ?? 0,
    approximated: summary?.approximated ?? false,
    periodStart: summary == null ? null : _day(summary.period.start),
    periodEnd: summary == null ? null : _day(summary.period.end),
  );
}

DateTime _day(Date d) => DateTime(d.year, d.month, d.day);

/// One row per Budget: its cells summed (BR-26). Only the first cell carries
/// the limit, so the sum holds it once.
List<BudgetView> _perBudget(List<BudgetView> cells) {
  final byId = <String, BudgetView>{};
  for (final c in cells) {
    final seen = byId[c.key];
    byId[c.key] = seen == null
        ? c
        : BudgetView(
            id: c.id,
            name: c.name,
            remainingMinor: seen.remainingMinor + c.remainingMinor,
            limitMinor: seen.limitMinor + c.limitMinor,
            target: c.target,
            targetDate: c.targetDate,
            parts: c.parts,
            requiredPerPeriodMinor: c.requiredPerPeriodMinor,
            kind: c.kind,
            period: c.period,
            defaultCategoryId: c.defaultCategoryId,
            icon: c.icon,
          );
  }
  return [...byId.values];
}

/// A Budget has a cell only once money is in it; the rest still belong in
/// the list, with nothing in them.
List<BudgetView> _withEmpty(List<BudgetView> held, Iterable<Envelope> all) {
  final seen = {for (final b in held) b.key};
  return [
    ...held,
    for (final e in all)
      if (!seen.contains(e.id)) _budget(e, 0, true, unfunded: true),
  ];
}

BudgetView _budget(
  Envelope e,
  int balanceMinor,
  bool first, {
  bool unfunded = false,
}) {
  final goal = e.targetMinor ?? e.budgetLimitMinor;
  return BudgetView(
    id: e.id,
    name: e.name,
    remainingMinor: balanceMinor,
    unfunded: unfunded,
    // Without a limit, what it holds is all there is to spend.
    // A SAVINGS Budget without a target has no goal to reach.
    limitMinor: goal == null
        ? (e.kind == 'SAVINGS' ? 0 : balanceMinor)
        : (first ? goal : 0),
    target: e.kind == 'SAVINGS',
    targetDate: e.targetDate == null
        ? null
        : DateTime(e.targetDate!.year, e.targetDate!.month, e.targetDate!.day),
    parts: [
      for (final p in e.targetParts)
        (name: p.name, amountMinor: p.amountMinor, paid: p.paid ?? false),
    ],
    requiredPerPeriodMinor: e.requiredPerPeriodMinor,
    kind: e.kind,
    period: e.budgetPeriod.name,
    defaultCategoryId: e.defaultCategoryId,
    icon: e.icon,
  );
}

/// The journals of `GET /journals` (newest first) as activity rows, oldest
/// first, which is what `sessionTransactions` expects.
///
/// Every type is a row, so the running balance of an account adds up from
/// one row to the next; a voided journal stays, marked, next to its
/// REVERSAL. Only a journal on an account [view] does not hold (archived)
/// is left out. A Budget [view] no longer has keeps the row with the
/// account only.
List<ActivityRecord> activityOf(List<JournalListItem> items, MoneyView view) {
  final accounts = <String, ({Place place, String label, bool budgeted})>{
    for (final w in view.wallets)
      if (w.pockets.isEmpty)
        w.id: (
          place: (walletId: w.id, pocket: null, budget: null),
          label: '${w.institutionName} · ${w.name}',
          budgeted: w.budgeted,
        )
      else
        for (final p in w.pockets)
          p.key: (
            place: (walletId: w.id, pocket: p.key, budget: null),
            label: '${w.institutionName} · ${p.name}',
            budgeted: w.budgeted,
          ),
  };
  final names = {for (final b in view.budgets) b.key: b.name};

  ActivitySide? side(JournalPosting? p) {
    final a = accounts[p?.accountId];
    if (p == null || a == null) return null;
    final name = names[p.envelopeId];
    return (
      place: (
        walletId: a.place.walletId,
        pocket: a.place.pocket,
        budget: name == null ? null : p.envelopeId,
      ),
      account: a.label,
      budget: name,
      budgeted:
          a.budgeted && (name != null || p.envelopeId == view.freeFundsId),
    );
  }

  final records = <ActivityRecord>[];
  for (final j in items.reversed) {
    final kind = switch (j.type) {
      JournalListItemTypeEnum.INCOME => ActivityKind.income,
      JournalListItemTypeEnum.EXPENSE => ActivityKind.expense,
      JournalListItemTypeEnum.ENVELOPE_TRANSFER => ActivityKind.transferBudgets,
      JournalListItemTypeEnum.ACCOUNT_TRANSFER => ActivityKind.transferAccounts,
      JournalListItemTypeEnum.FX_TRANSFER => ActivityKind.transferCurrencies,
      JournalListItemTypeEnum.ALLOCATION => ActivityKind.allocation,
      JournalListItemTypeEnum.ADJUSTMENT => ActivityKind.adjustment,
      JournalListItemTypeEnum.OPENING_BALANCE => ActivityKind.openingBalance,
      JournalListItemTypeEnum.ASSET_SALE => ActivityKind.assetSale,
      JournalListItemTypeEnum.REVERSAL => ActivityKind.reversal,
      _ => null,
    };
    if (kind == null) continue;
    final out = j.postings.where((p) => p.amountMinor < 0).firstOrNull;
    final into = j.postings.where((p) => p.amountMinor > 0).firstOrNull;
    final from = side(out);
    final to = side(into);
    // Each side the journal has must be one the view holds; the sides the
    // simple kinds need are the ones they always post.
    if ((out != null && from == null) || (into != null && to == null)) {
      continue;
    }
    final exchange = kind == ActivityKind.transferCurrencies;
    final posting =
        (kind == ActivityKind.expense || exchange ? out : into) ?? out ?? into;
    if (posting == null) continue;
    records.add(
      ActivityRecord(
        kind: kind,
        from: from,
        to: to,
        amountMinor: kind == ActivityKind.allocation
            ? j.postings.fold(
                0,
                (s, p) => p.amountMinor > 0 ? s + p.amountMinor : s,
              )
            : posting.amountMinor.abs(),
        currency: posting.currency.name,
        amountInMinor: exchange ? into!.amountMinor : null,
        currencyIn: exchange ? into!.currency.name : null,
        occurredAt: j.occurredAt,
        note: j.note,
        journalId: j.id,
        voided: j.reversedAt != null,
        originalAmountMinor: j.originalCurrency == posting.currency.name
            ? j.originalAmountMinor
            : null,
      ),
    );
  }
  return records;
}
