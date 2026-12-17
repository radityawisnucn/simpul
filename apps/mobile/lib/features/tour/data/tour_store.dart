import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Whether a user has finished or skipped the tour, kept on the device
/// (ADR-0018): there is no server field for it.
abstract interface class TourStore {
  Future<bool> seen(String userId);
  Future<void> markSeen(String userId);
}

class SecureTourStore implements TourStore {
  const SecureTourStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  String _key(String userId) => 'tour_seen_$userId';

  @override
  Future<bool> seen(String userId) async =>
      await _storage.read(key: _key(userId)) != null;

  @override
  Future<void> markSeen(String userId) =>
      _storage.write(key: _key(userId), value: '1');
}

final tourStoreProvider = Provider<TourStore>((_) => const SecureTourStore());
