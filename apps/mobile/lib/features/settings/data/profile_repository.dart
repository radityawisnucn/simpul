import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

import '../../../core/api_client.dart';

abstract interface class ProfileRepository {
  /// Saves the language (`id` or `en`) on the account. Failures are the
  /// generated client's `DioException`.
  Future<void> setLocale(String code);
}

class ApiProfileRepository implements ProfileRepository {
  ApiProfileRepository(this._api, this._xClient);

  final SimpulApi _api;
  final String _xClient;

  @override
  Future<void> setLocale(String code) async {
    await _api.getAuthApi().patchMe(
      xClient: _xClient,
      meUpdate: MeUpdate((b) => b..locale = MeUpdateLocaleEnum.valueOf(code)),
    );
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ApiProfileRepository(
    ref.watch(simpulApiProvider),
    ref.watch(xClientProvider),
  ),
);
