/// Bills that are not in the list yet, found in what was spent (ADR-0073).
library;

import 'bill.dart';
import 'bill_guess.dart';

typedef Spent = ({String name, int amountMinor, String currency, DateTime on});

typedef FoundBill = ({
  String name,
  int amountMinor,
  String currency,
  BillCycle cycle,

  /// When it is expected again.
  DateTime next,
});

/// How far back to look: three months of a monthly bill, with days to spare.
const finderDays = 100;

/// What comes back under one name at a steady pace: a service it knows after
/// two payments and a subscription after one, anything else after three of
/// about the same amount. [known] are names in the list or waved away.
List<FoundBill> findBills(
  List<Spent> spent, {
  required Iterable<String> known,
  required DateTime today,
}) {
  final skip = {for (final n in known) billWords(n)};
  final byName = <(String, String), List<Spent>>{};
  for (final s in spent) {
    final words = billWords(s.name);
    if (words.isEmpty || skip.contains(words)) continue;
    byName.putIfAbsent((words, s.currency), () => []).add(s);
  }
  final found = <FoundBill>[];
  for (final all in byName.values) {
    all.sort((a, b) => a.on.compareTo(b.on));
    final guess = guessBill(all.first.name);
    if (guess?.kind == BillKind.income) continue;
    final subscription = guess?.category.startsWith('subscriptions') ?? false;
    final gaps = [
      for (var i = 1; i < all.length; i++)
        // In UTC: a day with a clock change is still a day.
        DateTime.utc(all[i].on.year, all[i].on.month, all[i].on.day)
            .difference(
              DateTime.utc(
                all[i - 1].on.year,
                all[i - 1].on.month,
                all[i - 1].on.day,
              ),
            )
            .inDays,
    ];
    final amounts = [for (final s in all) s.amountMinor]..sort();
    final steady = (amounts.last - amounts.first) * 5 <= amounts.last;
    final BillCycle cycle;
    if (gaps.every((g) => g >= 26 && g <= 35) &&
        (guess != null
            ? all.length >= (subscription ? 1 : 2)
            : all.length >= 3 && steady)) {
      cycle = gaps.isEmpty ? guess!.cycle : BillCycle.monthly;
    } else if (all.length >= 4 && steady && gaps.every((g) => g == 7)) {
      cycle = BillCycle.weekly;
    } else {
      continue;
    }
    final last = all.last;
    final next = advanceDue(last.on, cycle);
    // A turn that was missed by more than ten days: it has stopped.
    if (next.isBefore(DateTime(today.year, today.month, today.day - 10))) {
      continue;
    }
    found.add((
      name: last.name.trim(),
      amountMinor: last.amountMinor,
      currency: last.currency,
      cycle: cycle,
      next: next,
    ));
  }
  return found..sort((a, b) => a.next.compareTo(b.next));
}

/// A bill whose last payment was another amount than it says.
typedef ChangedBill = ({Bill bill, int amountMinor, DateTime on});

/// What a waved away change is remembered by: a new amount asks again.
String changeKey(ChangedBill c) => '${billWords(c.bill.name)}@${c.amountMinor}';

/// The active [bills] last paid, in the history, with another amount.
List<ChangedBill> changedBills(
  List<Spent> spent,
  List<Bill> bills, {
  required Set<String> waved,
}) {
  final found = <ChangedBill>[];
  for (final bill in bills) {
    if (!bill.active || bill.kind != BillKind.expense) continue;
    final words = billWords(bill.name);
    final last = spent
        .where((s) => s.currency == bill.currency && billWords(s.name) == words)
        .fold<Spent?>(
          null,
          (last, s) => last == null || s.on.isAfter(last.on) ? s : last,
        );
    if (last == null || last.amountMinor == bill.amountMinor) continue;
    final change = (bill: bill, amountMinor: last.amountMinor, on: last.on);
    if (!waved.contains(changeKey(change))) found.add(change);
  }
  return found;
}
