/// What one month's spending went to (BR-49), largest first.
class CategoryReport {
  const CategoryReport({
    required this.currency,
    required this.items,
    this.foreignExcluded = false,
    this.excludedCount = 0,
    this.approximated = false,
  });

  final String currency;

  /// The category's code; null is spending without one.
  final List<({String? code, int spentMinor})> items;

  final bool foreignExcluded;
  final int excludedCount;
  final bool approximated;
}

/// A part of the donut; [label] is null for the rest together.
typedef Slice = ({String? label, int minor});

/// The [top] largest parts and the rest as one, so the ring never needs more
/// colours than can be told apart. Refunds can make a part zero or less: it
/// has no share to draw.
List<Slice> slicesOf(List<Slice> parts, {int top = 4}) {
  final sorted = [
    for (final p in parts)
      if (p.minor > 0) p,
  ]..sort((a, b) => b.minor.compareTo(a.minor));
  if (sorted.length <= top) return sorted;
  return [
    ...sorted.take(top),
    (label: null, minor: sorted.skip(top).fold(0, (sum, p) => sum + p.minor)),
  ];
}
