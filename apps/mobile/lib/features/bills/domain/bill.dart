enum BillKind { expense, income }

enum BillCycle { weekly, biweekly, monthly, quarterly, yearly }

/// A recurring expense or income (FR-REC-01).
class Bill {
  const Bill({
    required this.id,
    required this.name,
    required this.kind,
    required this.amountMinor,
    required this.cycle,
    required this.nextDue,
    this.anchorDay,
    this.walletName,
    this.budgetName,
  });

  final String id;
  final String name;
  final BillKind kind;
  final int amountMinor;
  final BillCycle cycle;
  final DateTime nextDue;

  /// Day of month the user picked; a short month clamps it for one cycle.
  final int? anchorDay;
  final String? walletName;
  final String? budgetName;

  /// The due date one cycle after [nextDue].
  DateTime nextAfter() => advanceDue(nextDue, cycle, anchorDay ?? nextDue.day);

  Bill copyWith({DateTime? nextDue}) => Bill(
    id: id,
    name: name,
    kind: kind,
    amountMinor: amountMinor,
    cycle: cycle,
    nextDue: nextDue ?? this.nextDue,
    anchorDay: anchorDay ?? this.nextDue.day,
    walletName: walletName,
    budgetName: budgetName,
  );
}

/// One cycle after [due]. [anchorDay] is the day month-based cycles return to
/// when a shorter month clamped it.
DateTime advanceDue(DateTime due, BillCycle cycle, [int? anchorDay]) {
  DateTime months(int n) {
    final first = DateTime(due.year, due.month + n);
    final last = DateTime(first.year, first.month + 1, 0).day;
    final day = anchorDay ?? due.day;
    return DateTime(first.year, first.month, day > last ? last : day);
  }

  return switch (cycle) {
    BillCycle.weekly => DateTime(due.year, due.month, due.day + 7),
    BillCycle.biweekly => DateTime(due.year, due.month, due.day + 14),
    BillCycle.monthly => months(1),
    BillCycle.quarterly => months(3),
    BillCycle.yearly => months(12),
  };
}

/// Expenses split by how close they are; income is kept apart.
class BillGroups {
  const BillGroups({
    required this.overdue,
    required this.soon,
    required this.later,
    required this.income,
  });

  final List<Bill> overdue;
  final List<Bill> soon;
  final List<Bill> later;
  final List<Bill> income;
}

/// "Soon" reaches 30 days ahead; the mockup (S57) draws the line there.
const soonDays = 30;

BillGroups groupBills(List<Bill> bills, DateTime today) {
  final sorted = [...bills]..sort((a, b) => a.nextDue.compareTo(b.nextDue));
  final overdue = <Bill>[],
      soon = <Bill>[],
      later = <Bill>[],
      income = <Bill>[];
  final edge = DateTime(today.year, today.month, today.day + soonDays);
  for (final b in sorted) {
    if (b.kind == BillKind.income) {
      income.add(b);
    } else if (b.nextDue.isBefore(today)) {
      overdue.add(b);
    } else if (b.nextDue.isAfter(edge)) {
      later.add(b);
    } else {
      soon.add(b);
    }
  }
  return BillGroups(overdue: overdue, soon: soon, later: later, income: income);
}

/// Expenses still to pay this month, overdue ones included.
int unpaidThisMonth(List<Bill> bills, DateTime today) => bills
    .where(
      (b) =>
          b.kind == BillKind.expense &&
          (b.nextDue.isBefore(today) ||
              (b.nextDue.year == today.year && b.nextDue.month == today.month)),
    )
    .fold(0, (sum, b) => sum + b.amountMinor);
