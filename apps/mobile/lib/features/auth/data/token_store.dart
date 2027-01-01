import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/platform_capabilities.dart';

/// Where the refresh token lives between app launches.
abstract interface class TokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

/// Android: Keystore-backed storage (ADR-0013).
class SecureTokenStore implements TokenStore {
  const SecureTokenStore([this._storage = const FlutterSecureStorage()]);

  static const _key = 'refresh_token';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String token) => _storage.write(key: _key, value: token);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// Web: the refresh token is an httpOnly cookie the app never sees.
class CookieTokenStore implements TokenStore {
  const CookieTokenStore();

  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String token) async {}

  @override
  Future<void> clear() async {}
}

final tokenStoreProvider = Provider<TokenStore>(
  (ref) => ref.watch(platformCapabilitiesProvider).isWeb
      ? const CookieTokenStore()
      : const SecureTokenStore(),
);

/// The short-lived access token, kept in memory only.
class AccessTokenHolder {
  String? value;

  /// Whose token [value] is.
  String? userId;
}

final accessTokenHolderProvider = Provider<AccessTokenHolder>(
  (ref) => AccessTokenHolder(),
);
