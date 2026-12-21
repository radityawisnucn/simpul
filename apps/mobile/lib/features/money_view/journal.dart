/// Money moves recorded in memory until the ledger API exists (TKT-10).
/// Append-only: balances are derived by applying the entries in order.
library;

import 'money_view.dart';

/// One side of a move. [pocket] is set exactly when the Wallet has Pockets;
/// a null [budget] means Dana Bebas, or nothing for a tracking Wallet.
/// Both hold keys: the server id, the name only in the sample.
typedef Place = ({String walletId, String? pocket, String? budget});

/// Spending has only [from], income only [to], a transfer both.
class Entry {
  const Entry({
    this.from,
    this.to,
    required this.amountMinor,
    this.amountInMinor,
    required this.title,
    required this.detail,
    this.opens,
  });

  final Place? from;
  final Place? to;
  final int amountMinor;

  /// What arrives when the two accounts differ in currency (FR-TRF-03);
  /// [amountMinor] is what leaves.
  final int? amountInMinor;
  final String title;
  final String detail;

  /// A Budget that does not exist yet; [to] names it, and it is added to
  /// that account before the amount moves.
  final BudgetView? opens;
}

enum EntryError { amount, place, samePlace, currency, insufficient }

/// The account behind [place]: a Pocket, or a Wallet without Pockets.
({WalletView wallet, PocketView? pocket})? _account(
  MoneyView view,
  Place place,
) {
  final wallet = view.wallets.where((w) => w.id == place.walletId).firstOrNull;
  if (wallet == null) return null;
  final pocket = wallet.pockets.where((p) => p.key == place.pocket).firstOrNull;
  if (wallet.pockets.isEmpty ? place.pocket != null : pocket == null) {
    return null;
  }
  final budgets = pocket?.budgets ?? wallet.budgets;
  if (place.budget != null &&
      !(wallet.budgeted && budgets.any((b) => b.key == place.budget))) {
    return null;
  }
  return (wallet: wallet, pocket: pocket);
}

/// [view] with the Budget [entry] opens, once, in its account.
MoneyView _opened(MoneyView view, Entry entry) {
  final goal = entry.opens;
  final to = entry.to;
  if (goal == null || to == null) return view;
  final account = _account(view, (
    walletId: to.walletId,
    pocket: to.pocket,
    budget: null,
  ));
  if (account == null || !account.wallet.budgeted) return view;
  List<BudgetView> add(List<BudgetView> all) =>
      all.any((b) => b.key == goal.key) ? all : [...all, goal];
  return view.copyWith(
    budgets: add(view.budgets),
    wallets: [
      for (final w in view.wallets)
        if (w.id != to.walletId)
          w
        else
          w.copyWith(
            balanceMinor: w.balanceMinor,
            freeFundsMinor: w.freeFundsMinor,
            budgets: to.pocket == null ? add(w.budgets) : w.budgets,
            pockets: [
              for (final p in w.pockets)
                if (p.key != to.pocket)
                  p
                else
                  PocketView(
                    id: p.id,
                    name: p.name,
                    balanceMinor: p.balanceMinor,
                    freeFundsMinor: p.freeFundsMinor,
                    budgets: add(p.budgets),
                  ),
            ],
          ),
    ],
  );
}

/// Null when [entry] can be recorded. Budgets may go below zero, an account
/// may not (BR-03).
EntryError? checkEntry(MoneyView view, Entry entry) {
  view = _opened(view, entry);
  final Entry(:from, :to, :amountMinor, :amountInMinor) = entry;
  if (amountMinor <= 0) return EntryError.amount;
  final source = from == null ? null : _account(view, from);
  final target = to == null ? null : _account(view, to);
  if ((from == null && to == null) ||
      (from != null && source == null) ||
      (to != null && target == null)) {
    return EntryError.place;
  }
  if (from == to) return EntryError.samePlace;
  if (source == null) return null;
  // Exchange needs the amount that arrives too (FR-TRF-03).
  if (target != null &&
      target.wallet.currency != source.wallet.currency &&
      (amountInMinor ?? 0) <= 0) {
    return EntryError.currency;
  }
  final sameAccount =
      from!.walletId == to?.walletId && from.pocket == to?.pocket;
  final balance = source.pocket?.balanceMinor ?? source.wallet.balanceMinor;
  return !sameAccount && amountMinor > balance ? EntryError.insufficient : null;
}

/// Adds [delta] to the account at [place] and to its cell.
MoneyView _post(MoneyView view, Place place, int delta) {
  final (:wallet, :pocket) = _account(view, place)!;
  final free = wallet.budgeted && place.budget == null ? delta : 0;
  final key = place.budget;
  List<BudgetView> bump(List<BudgetView> budgets) => [
    for (final b in budgets) b.key == key ? b.add(delta) : b,
  ];

  return view.copyWith(
    freeFundsMinor:
        view.freeFundsMinor + (wallet.currency == view.currency ? free : 0),
    budgets: bump(view.budgets),
    wallets: [
      for (final w in view.wallets)
        if (w.id != wallet.id)
          w
        else
          w.copyWith(
            balanceMinor: w.balanceMinor + delta,
            freeFundsMinor: w.freeFundsMinor + (pocket == null ? free : 0),
            budgets: pocket == null ? bump(w.budgets) : w.budgets,
            pockets: [
              for (final p in w.pockets)
                if (p.key != pocket?.key)
                  p
                else
                  PocketView(
                    id: p.id,
                    name: p.name,
                    balanceMinor: p.balanceMinor + delta,
                    freeFundsMinor: p.freeFundsMinor + free,
                    budgets: bump(p.budgets),
                  ),
            ],
          ),
    ],
  );
}

/// [view] after [entry]; unchanged when [checkEntry] refuses it.
MoneyView applyEntry(MoneyView view, Entry entry) {
  if (checkEntry(view, entry) != null) return view;
  final Entry(:from, :to, :amountMinor, :amountInMinor) = entry;
  var next = _opened(view, entry);
  if (from != null) next = _post(next, from, -amountMinor);
  if (to != null) next = _post(next, to, amountInMinor ?? amountMinor);

  final currency = _account(view, (from ?? to)!)!.wallet.currency;
  final counts = currency == view.currency;
  final transfer = from != null && to != null;
  return next.copyWith(
    spentMinor: next.spentMinor + (counts && to == null ? amountMinor : 0),
    incomeMinor: next.incomeMinor + (counts && from == null ? amountMinor : 0),
    // The server's daily figure (BR-46) is stale once Dana Bebas moves.
    dropSafePerDay: next.freeFundsMinor != view.freeFundsMinor,
    transactions: [
      TransactionView(
        title: entry.title,
        detail: entry.detail,
        amountMinor: from != null && !transfer ? -amountMinor : amountMinor,
        currency: currency,
        transfer: transfer,
        budget: from?.budget ?? to?.budget,
      ),
      ...next.transactions,
    ],
  );
}
