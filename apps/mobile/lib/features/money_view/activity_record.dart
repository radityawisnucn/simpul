import 'journal.dart';

enum ActivityKind { expense, income, transferBudgets, transferAccounts }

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
    required this.occurredAt,
    this.note,
  });

  final ActivityKind kind;
  final ActivitySide? from;
  final ActivitySide? to;
  final int amountMinor;
  final String currency;
  final DateTime occurredAt;
  final String? note;
}
