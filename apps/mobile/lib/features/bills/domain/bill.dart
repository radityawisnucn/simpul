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
    this.categoryId,
    this.note,
  });

  /// What its payments are filed under (BR-10).
  final String? categoryId;
  final String? note;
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
    categoryId: categoryId,
    note: note,
  );
}

/// An expense settled for [amountMinor], and the day it was paid.
typedef Payment = ({Bill bill, int amountMinor, DateTime on});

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
    this.categoryId,
    this.note,
  });

  /// What its payments are filed under (BR-10); null leaves it to the Budget.
  final String? categoryId;
  final String? note;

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
    this.categoryId,
    this.note,
  });

  /// Null keeps them; an empty [note] too, as the client cannot send none.
  final String? categoryId;
  final String? note;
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

  /// Expenses settled, in any currency.
  final List<Payment> paid;

  /// An item in another currency is not in [monthlyTotalMinor].
  final bool excludesForeign;

  /// The base currency of [monthlyTotalMinor].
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

/// A bill in a month: the first date it falls due there and how often.
typedef MonthBill = ({Bill bill, DateTime on, int times});

typedef BillMonth = ({
  List<MonthBill> toPay,
  List<MonthBill> later,
  List<MonthBill> income,
  List<MonthBill> paused,
});

BillMonth billsOfMonth(List<Bill> bills, DateTime month, DateTime today) =>
    billsIn(
      bills,
      DateTime(month.year, month.month),
      DateTime(month.year, month.month + 1),
      today,
    );

/// The bills from [first] up to [end], soonest first. The time [today] is in
/// also takes what is overdue, what comes after it and what is paused; another
/// has only what falls due in it.
BillMonth billsIn(
  List<Bill> bills,
  DateTime first,
  DateTime end,
  DateTime today,
) {
  final current = !today.isBefore(first) && today.isBefore(end);
  final BillMonth out = (toPay: [], later: [], income: [], paused: []);
  for (final b in bills) {
    if (!b.active) {
      if (current) out.paused.add((bill: b, on: b.nextDue, times: 1));
      continue;
    }
    DateTime? on;
    var times = 0;
    for (
      var due = b.nextDue;
      due.isBefore(end);
      due = advanceDue(due, b.cycle, b.anchorDay ?? b.nextDue.day)
    ) {
      if (!current && due.isBefore(first)) continue;
      on ??= due;
      times++;
    }
    if (on == null && !current) continue;
    final row = (bill: b, on: on ?? b.nextDue, times: on == null ? 1 : times);
    if (b.kind == BillKind.income) {
      out.income.add(row);
    } else {
      (on == null ? out.later : out.toPay).add(row);
    }
  }
  for (final list in [out.toPay, out.later, out.income, out.paused]) {
    list.sort((a, b) => a.on.compareTo(b.on));
  }
  return out;
}

/// What [rows] in [currency] come to, every due date counted.
int sumOf(List<MonthBill> rows, String currency) => rows
    .where((d) => d.bill.currency == currency)
    .fold(0, (sum, d) => sum + d.bill.amountMinor * d.times);

/// Expenses in [currency] still to pay this month, overdue ones included.
int unpaidThisMonth(List<Bill> bills, DateTime today, String currency) =>
    sumOf(billsOfMonth(bills, today, today).toPay, currency);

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
