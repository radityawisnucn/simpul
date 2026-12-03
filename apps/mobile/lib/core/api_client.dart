import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

import '../app/config.dart';
import 'platform_capabilities.dart';

/// The generated API client, shared by every feature.
final simpulApiProvider = Provider<SimpulApi>((ref) {
  final api = SimpulApi(
    basePathOverride: AppConfig.fromEnvironment().apiBaseUrl,
    // No auth interceptors yet: tokens arrive in TKT-03.
    interceptors: const [],
  );
  // Spec 9.1: every request says which client sent it.
  api.dio.options.headers['X-Client'] =
      ref.watch(platformCapabilitiesProvider).isWeb ? 'web' : 'android';
  return api;
});
