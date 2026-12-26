/// Days in a row with something recorded (BR-50). Every date is a local
/// midnight.
class Streak {
  const Streak({
    required this.today,
    required this.current,
    required this.longest,
    required this.total,
    required this.days,
  });

  /// From [recorded], for the sample; the server counts everything else. A
  /// run that reaches yesterday is alive: today is not over.
  factory Streak.of(Iterable<DateTime> recorded, DateTime today) {
    final days = {for (final d in recorded) DateTime(d.year, d.month, d.day)};
    var longest = 0;
    var current = 0;
    for (final d in days) {
      if (days.contains(DateTime(d.year, d.month, d.day - 1))) continue;
      var run = 1;
      while (days.contains(DateTime(d.year, d.month, d.day + run))) {
        run++;
      }
      if (run > longest) longest = run;
      final last = DateTime(d.year, d.month, d.day + run - 1);
      if (!last.isBefore(DateTime(today.year, today.month, today.day - 1))) {
        current = run;
      }
    }
    return Streak(
      today: today,
      current: current,
      longest: longest,
      total: days.length,
      days: days,
    );
  }

  final DateTime today;
  final int current;
  final int longest;
  final int total;

  /// The recorded days of the range asked for.
  final Set<DateTime> days;

  bool get recordedToday => days.contains(today);
}
