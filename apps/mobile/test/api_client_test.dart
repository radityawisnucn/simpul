import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/api_client.dart';
import 'package:simpul/core/platform_capabilities.dart';

String? _xClient(PlatformCapabilities caps) {
  final container = ProviderContainer(
    overrides: [platformCapabilitiesProvider.overrideWithValue(caps)],
  );
  addTearDown(container.dispose);
  return container.read(simpulApiProvider).dio.options.headers['X-Client']
      as String?;
}

void main() {
  test('web build sends X-Client: web (spec 9.1)', () {
    expect(_xClient(const WebCapabilities()), 'web');
  });

  test('Android build sends X-Client: android (spec 9.1)', () {
    expect(_xClient(const AndroidCapabilities()), 'android');
  });
}
