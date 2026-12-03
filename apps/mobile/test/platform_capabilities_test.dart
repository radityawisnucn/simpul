import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/platform_capabilities.dart';

void main() {
  test(
    'web build (PWA) has no brightness, biometrics or local notifications',
    () {
      const caps = WebCapabilities();
      expect(caps.canSetBrightness, isFalse);
      expect(caps.hasBiometrics, isFalse);
      expect(caps.hasLocalNotifications, isFalse);
    },
  );

  test('Android APK has brightness, biometrics and local notifications', () {
    const caps = AndroidCapabilities();
    expect(caps.canSetBrightness, isTrue);
    expect(caps.hasBiometrics, isTrue);
    expect(caps.hasLocalNotifications, isTrue);
  });
}
