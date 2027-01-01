import 'package:flutter/foundation.dart';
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

  test('the iPhone build claims nothing that has no native code behind it', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final caps = PlatformCapabilities.current();
    expect(caps.isWeb, isFalse);
    expect(caps.canSetBrightness, isFalse);
    expect(caps.hasBiometrics, isFalse);
    expect(caps.hasLocalNotifications, isFalse);
    expect(caps.unreportedBottomInset, 0);
  });

  test('only Android signs in to Google with the client id of the web', () {
    expect(const WebCapabilities().hasOwnGoogleClient, isTrue);
    expect(const IosCapabilities().hasOwnGoogleClient, isTrue);
    expect(const AndroidCapabilities().hasOwnGoogleClient, isFalse);
  });
}
