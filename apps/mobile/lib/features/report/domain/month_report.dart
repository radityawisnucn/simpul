/// What came in and went out over one calendar month, in [currency].
class MonthReport {
  const MonthReport({
    required this.currency,
    required this.inflowMinor,
    required this.outflowMinor,
    this.foreignExcluded = false,
    this.excludedCount = 0,
  });

  final String currency;
  final int inflowMinor;
  final int outflowMinor;

  /// A journal in another currency is not in the figures (BR-35).
  final bool foreignExcluded;

  /// How many journals that left out.
  final int excludedCount;

  int get netMinor => inflowMinor - outflowMinor;
}
