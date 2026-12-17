import 'package:simpul/features/tour/data/tour_store.dart';

/// Remembers in memory what the real store keeps on the device.
class FakeTourStore implements TourStore {
  FakeTourStore({Set<String>? seen, this.fails = false}) : seen_ = seen ?? {};

  final Set<String> seen_;

  /// A store that cannot be reached, as in a broken keystore.
  final bool fails;

  @override
  Future<bool> seen(String userId) async {
    if (fails) throw StateError('keystore');
    return seen_.contains(userId);
  }

  @override
  Future<void> markSeen(String userId) async {
    if (fails) throw StateError('keystore');
    seen_.add(userId);
  }
}
