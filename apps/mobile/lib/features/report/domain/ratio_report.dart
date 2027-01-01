import 'package:simpul_api/simpul_api.dart' show EnvelopeKind;

/// One Budget kind's part of the spending, against the user's target (BR-39).
class RatioKind {
  const RatioKind(
    this.kind,
    this.spentMinor,
    this.shareTenths,
    this.targetPercent,
  );

  final EnvelopeKind kind;
  final int spentMinor;

  /// Tenths of a percent: 333 is 33.3%.
  final int shareTenths;
  final int targetPercent;
}

/// Spending of the income period by Budget kind, in [currency].
class RatioReport {
  const RatioReport({
    required this.currency,
    required this.kinds,
    required this.unassignedMinor,
    this.foreignExcluded = false,
    this.excludedCount = 0,
    this.approximated = false,
  });

  final String currency;

  /// Needs, Wants, Savings, in that order.
  final List<RatioKind> kinds;

  /// Spending from Free Funds or a tracking Wallet; no part of the shares.
  final int unassignedMinor;
  final bool foreignExcluded;
  final int excludedCount;
  final bool approximated;

  int get spentMinor => kinds.fold(0, (sum, k) => sum + k.spentMinor);
}
