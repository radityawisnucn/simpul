import '../../wealth/domain/asset.dart' show FxStamp;

/// The one rate of a demo on sample data (the same the sample Wealth uses).
final sampleFxStamp = FxStamp(
  rate: '16250',
  rateDate: DateTime(2026, 12, 7),
  stale: false,
);
