import 'package:simpul_api/simpul_api.dart' as api;

import '../../../core/api_error.dart';
import '../../wealth/domain/asset.dart';
import '../domain/sample_fx.dart';

/// A rate date is a calendar day, with no time zone shift.
FxStamp fxStampOf(String rate, api.Date date, bool stale) => FxStamp(
  rate: rate,
  rateDate: DateTime(date.year, date.month, date.day),
  stale: stale,
);

/// The newest USD to IDR reference rate (FR-FX-02).
abstract interface class FxRepository {
  /// Null while the server holds no rate (503 `FX_UNAVAILABLE`); any other
  /// failure is the generated client's `DioException`.
  Future<FxStamp?> latest();
}

class ApiFxRepository implements FxRepository {
  ApiFxRepository(this._api);

  final api.SimpulApi _api;

  @override
  Future<FxStamp?> latest() async {
    try {
      final fx = (await _api.getFxApi().getFxLatest()).data!;
      return fxStampOf(fx.rate, fx.rateDate, fx.stale);
    } catch (e) {
      if (problemCode(e) == 'FX_UNAVAILABLE') return null;
      rethrow;
    }
  }
}

/// A demo on sample data holds one rate and never calls the server (D-75);
/// it is the one the sample Wealth uses.
class SampleFxRepository implements FxRepository {
  const SampleFxRepository();

  @override
  Future<FxStamp?> latest() async =>
      FxStamp(rate: '16250', rateDate: DateTime(2026, 12, 7), stale: false);
}
