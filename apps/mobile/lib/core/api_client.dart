import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

import '../app/config.dart';
import '../features/auth/data/auth_interceptor.dart';
import '../features/auth/data/token_store.dart';
import '../features/auth/presentation/session_controller.dart';
import 'http_credentials.dart';
import 'platform_capabilities.dart';

/// Value of the `X-Client` header (spec 9.1); session endpoints take it as a parameter.
/// The iPhone build says android too: both keep the refresh token themselves (ADR-0066).
String xClientFor(PlatformCapabilities platform) =>
    platform.isWeb ? 'web' : 'android';

final xClientProvider = Provider<String>(
  (ref) => xClientFor(ref.watch(platformCapabilitiesProvider)),
);

/// The generated API client, shared by every feature.
final simpulApiProvider = Provider<SimpulApi>((ref) {
  final api = SimpulApi(
    basePathOverride: AppConfig.fromEnvironment().apiBaseUrl,
    interceptors: const [],
  );
  api.dio.options.headers['X-Client'] = ref.watch(xClientProvider);
  configureCredentials(api.dio);
  api.dio.interceptors.add(
    AuthInterceptor(
      ref.watch(accessTokenHolderProvider),
      // Read lazily: the session controller depends on this provider.
      () => ref.read(sessionControllerProvider.notifier).refreshAccess(),
      api.dio,
    ),
  );
  return api;
});
