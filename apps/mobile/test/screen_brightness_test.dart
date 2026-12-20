import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/platform_capabilities.dart';
import 'package:simpul/core/screen_brightness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <String>[];
  Object? failure;

  setUp(() {
    calls.clear();
    failure = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ChannelScreenBrightness.channel, (
          call,
        ) async {
          calls.add(call.method);
          if (failure case final e?) throw e;
          return null;
        });
  });

  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ChannelScreenBrightness.channel, null),
  );

  test('the channel is named after the Android package', () {
    expect(ChannelScreenBrightness.channel.name, 'id.simpul.simpul/brightness');
  });

  test('setMax and restore call the platform by those names', () async {
    const brightness = ChannelScreenBrightness();
    await brightness.setMax();
    await brightness.restore();
    expect(calls, ['setMax', 'restore']);
  });

  test('a platform failure does not reach the screen', () async {
    failure = PlatformException(code: 'x');
    await const ChannelScreenBrightness().setMax();
    expect(calls, ['setMax']);
  });

  test('no handler on the platform is not an error either', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ChannelScreenBrightness.channel, null);
    await const ChannelScreenBrightness().restore();
  });

  test('the provider follows the platform capability', () {
    ProviderContainer with_(PlatformCapabilities caps) => ProviderContainer(
      overrides: [platformCapabilitiesProvider.overrideWithValue(caps)],
    );
    final android = with_(const AndroidCapabilities());
    final web = with_(const WebCapabilities());
    addTearDown(android.dispose);
    addTearDown(web.dispose);

    expect(
      android.read(screenBrightnessProvider),
      isA<ChannelScreenBrightness>(),
    );
    expect(web.read(screenBrightnessProvider), isA<NoScreenBrightness>());
  });
}
