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
    this.accountId,
    this.budgetId,
    this.active = true,
    this.monthlyEquivalentMinor,
    this.lastSettledAt,
    this.currency = 'IDR',
  });

  final String id;
  final String name;
  final BillKind kind;
  final int amountMinor;
  final BillCycle cycle;
  final DateTime nextDue;

  /// Day of month the user picked; a short month clamps it for one cycle.
  final int? anchorDay;

  /// The Pocket, or the Wallet without Pockets, the money moves in.
  final String? accountId;
  final String? budgetId;

  /// A paused item keeps its place but is never due.
  final bool active;

  /// The monthly cost (BR-34); null for an item in another currency.
  final int? monthlyEquivalentMinor;
  final DateTime? lastSettledAt;

  /// The currency of the account the item moves money in.
  final String currency;

  /// The due date one cycle after [nextDue].
  DateTime nextAfter() => advanceDue(nextDue, cycle, anchorDay ?? nextDue.day);

  Bill copyWith({DateTime? nextDue, bool? active}) => Bill(
    id: id,
    name: name,
    kind: kind,
    amountMinor: amountMinor,
    cycle: cycle,
    nextDue: nextDue ?? this.nextDue,
    anchorDay: anchorDay ?? this.nextDue.day,
    accountId: accountId,
    budgetId: budgetId,
    active: active ?? this.active,
    monthlyEquivalentMinor: monthlyEquivalentMinor,
    lastSettledAt: lastSettledAt,
    currency: currency,
  );
}

/// What the form sends to create an item.
class BillInput {
  const BillInput({
    required this.kind,
    required this.name,
    required this.amountMinor,
    required this.accountId,
    this.budgetId,
    required this.cycle,
    required this.anchorDate,
    this.currency = 'IDR',
  });

  final BillKind kind;
  final String name;
  final int amountMinor;
  final String accountId;
  final String? budgetId;
  final BillCycle cycle;
  final DateTime anchorDate;

  /// The account's currency; the server takes it from the account, the
  /// in-memory sample from here.
  final String currency;
}

/// What the form sends to change an item. The kind and the account stay.
/// [budgetId] and [anchorDate] are left out when null: the server cannot be
/// told "no Budget" through the generated client, and a new anchor moves the
/// due date (BR-37), so only a date the user picked is sent.
class BillEdit {
  const BillEdit({
    required this.name,
    required this.amountMinor,
    required this.cycle,
    this.budgetId,
    this.anchorDate,
  });

  final String name;
  final int amountMinor;
  final BillCycle cycle;
  final String? budgetId;
  final DateTime? anchorDate;
}

/// The items and what the active expenses cost a month (BR-34).
class BillList {
  const BillList({
    required this.bills,
    required this.monthlyTotalMinor,
    this.excludesForeign = false,
    this.paid = const [],
    this.currency = 'IDR',
  });

  final List<Bill> bills;
  final int monthlyTotalMinor;

  /// Expenses settled, with the day they were paid.
  final List<({int amountMinor, DateTime on})> paid;

  /// An item in another currency is not in [monthlyTotalMinor].
  final bool excludesForeign;

  /// The base currency of [monthlyTotalMinor] and [paid].
  final String currency;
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
    this.paused = const [],
  });

  final List<Bill> paused;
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
      income = <Bill>[],
      paused = <Bill>[];
  final edge = DateTime(today.year, today.month, today.day + soonDays);
  for (final b in sorted) {
    if (!b.active) {
      paused.add(b);
    } else if (b.kind == BillKind.income) {
      income.add(b);
    } else if (b.nextDue.isBefore(today)) {
      overdue.add(b);
    } else if (b.nextDue.isAfter(edge)) {
      later.add(b);
    } else {
      soon.add(b);
    }
  }
  return BillGroups(
    overdue: overdue,
    soon: soon,
    later: later,
    income: income,
    paused: paused,
  );
}

/// Expenses in [currency] still to pay this month, overdue ones included.
int unpaidThisMonth(List<Bill> bills, DateTime today, String currency) => bills
    .where(
      (b) =>
          b.active &&
          b.currency == currency &&
          b.kind == BillKind.expense &&
          (b.nextDue.isBefore(today) ||
              (b.nextDue.year == today.year && b.nextDue.month == today.month)),
    )
    .fold(0, (sum, b) => sum + b.amountMinor);

/// One day a bill falls due.
typedef Due = ({Bill bill, DateTime on});

/// Every due date of the active [bills] inside the month of [month], oldest
/// first. A bill counts from its next due date on: what was settled is past.
List<Due> duesInMonth(List<Bill> bills, DateTime month) {
  final first = DateTime(month.year, month.month);
  final end = DateTime(month.year, month.month + 1);
  final out = <Due>[];
  for (final b in bills) {
    if (!b.active) continue;
    var on = b.nextDue;
    while (on.isBefore(end)) {
      if (!on.isBefore(first)) out.add((bill: b, on: on));
      on = advanceDue(on, b.cycle, b.anchorDay ?? b.nextDue.day);
    }
  }
  return out..sort((a, b) => a.on.compareTo(b.on));
}
