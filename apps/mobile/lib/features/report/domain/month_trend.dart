/// What came in and went out over one calendar month.
class MonthFlow {
  const MonthFlow(this.year, this.month, this.inflowMinor, this.outflowMinor);

  final int year;
  final int month;
  final int inflowMinor;
  final int outflowMinor;
}

/// Month by month flow, oldest first, in [currency].
class MonthTrend {
  const MonthTrend({
    required this.currency,
    required this.months,
    this.approximated = false,
  });

  final String currency;
  final List<MonthFlow> months;
  final bool approximated;

  bool get isEmpty =>
      months.every((m) => m.inflowMinor == 0 && m.outflowMinor == 0);
}
