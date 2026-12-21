import 'package:simpul/features/fx/data/fx_repository.dart';
import 'package:simpul/features/wealth/domain/asset.dart';

/// Answers [latest] with [stamp] (null: no rate stored), or throws [error].
class FakeFxRepository implements FxRepository {
  FakeFxRepository(this.stamp);

  FxStamp? stamp;
  Object? error;
  var asked = 0;

  @override
  Future<FxStamp?> latest() async {
    asked++;
    if (error case final e?) throw e;
    return stamp;
  }
}
