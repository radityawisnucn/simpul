import 'journal.dart';

enum ActivityKind {
  expense,
  income,
  transferBudgets,
  transferAccounts,

  /// Between a USD and an IDR account: [ActivityRecord.amountMinor] leaves,
  /// [ActivityRecord.amountInMinor] arrives.
  transferCurrencies,

  /// Dana Bebas into the Budgets of one Wallet.
  allocation,

  /// A balance correction; one side only, which says the sign.
  adjustment,
  openingBalance,

  /// Money received for an asset (ADR-0040); no income.
  assetSale,

  /// The mirror of a voided journal; its sides are the original's, flipped.
  reversal,
}

/// One side of a recorded move: where, and the names it had then. A null
/// [budget] is Dana Bebas on a [budgeted] account.
typedef ActivitySide = ({
  Place place,
  String account,
  String? budget,
  bool budgeted,
});

/// A move the server accepted, kept for display only (D-75 decision 5). It
/// holds no localized text, so a language switch relabels it.
class ActivityRecord {
  const ActivityRecord({
    required this.kind,
    this.from,
    this.to,
    required this.amountMinor,
    required this.currency,
    this.amountInMinor,
    this.currencyIn,
    required this.occurredAt,
    this.note,
    this.journalId,
    this.voided = false,
    this.originalAmountMinor,
  });

  final ActivityKind kind;
  final ActivitySide? from;
  final ActivitySide? to;
  final int amountMinor;
  final String currency;

  /// What arrived, and in which currency; only for [ActivityKind.transferCurrencies].
  final int? amountInMinor;
  final String? currencyIn;
  final DateTime occurredAt;
  final String? note;

  /// The server's journal; null for a move kept only in memory.
  final String? journalId;

  /// The journal was voided; its [ActivityKind.reversal] is a row of its own.
  final bool voided;

  /// The first amount of an amended journal, in [currency].
  final int? originalAmountMinor;
}
