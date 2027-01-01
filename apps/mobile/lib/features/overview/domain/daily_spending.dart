/// Spending day by day over a month and the one before it (BR-35).
class DailySpending {
  const DailySpending({
    required this.currency,
    required this.days,
    required this.before,
    this.approximated = false,
    this.foreignExcluded = false,
    this.excludedCount = 0,
  });

  final String currency;

  /// From the 1st to today, then the whole month before.
  final List<int> days;
  final List<int> before;
  final bool approximated;

  /// Foreign journals of either month left out for want of a rate (BR-35).
  final bool foreignExcluded;
  final int excludedCount;

  int get spentMinor => days.fold(0, (sum, d) => sum + d);

  /// How this month so far differs from the same days of the month before, in
  /// tenths of a percent; null when nothing was spent then.
  int? get changeTenths {
    final then = before.take(days.length).fold(0, (sum, d) => sum + d);
    return then <= 0 ? null : ((spentMinor - then) / then * 1000).round();
  }
}

/// Running totals of [days].
List<int> cumulative(List<int> days) {
  var sum = 0;
  return [for (final d in days) sum += d];
}
