import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

import '../../../app/config.dart';

/// Starts a demo workspace and returns the demo user's display name.
abstract interface class DemoRepository {
  Future<String> startDemo();
}

class ApiDemoRepository implements DemoRepository {
  ApiDemoRepository(this._api);

  final SimpulApi _api;

  @override
  Future<String> startDemo() async {
    final response = await _api.getAuthApi().postAuthDemo();
    return response.data!.user.displayName;
  }
}

final simpulApiProvider = Provider<SimpulApi>(
  // No auth interceptors yet: tokens arrive in TKT-03.
  (ref) => SimpulApi(
    basePathOverride: AppConfig.fromEnvironment().apiBaseUrl,
    interceptors: const [],
  ),
);

final demoRepositoryProvider = Provider<DemoRepository>(
  (ref) => ApiDemoRepository(ref.watch(simpulApiProvider)),
);
