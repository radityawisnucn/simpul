/// Both days included.
typedef Span = (DateTime, DateTime);

/// A calendar month, its first day to its last.
Span monthSpan(int year, int month) =>
    (DateTime(year, month), DateTime(year, month + 1, 0));

/// The days of [span] up to [today], at least one: what an average is over.
int daysSoFar(Span span, DateTime today) {
  final (from, to) = span;
  final end = to.isAfter(today) ? today : to;
  final days =
      DateTime.utc(
        end.year,
        end.month,
        end.day,
      ).difference(DateTime.utc(from.year, from.month, from.day)).inDays +
      1;
  return days < 1 ? 1 : days;
}

/// The same day [months] earlier, or the last day of that month when it is
/// shorter.
DateTime monthsBefore(DateTime day, int months) {
  final last = DateTime(day.year, day.month - months + 1, 0);
  return day.day > last.day ? last : DateTime(last.year, last.month, day.day);
}
