import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the current build can do (spec 12.7). The only place allowed to read `kIsWeb`.
abstract interface class PlatformCapabilities {
  bool get isWeb;
  bool get canSetBrightness;
  bool get hasBiometrics;
  bool get hasLocalNotifications;

  /// Room for the home indicator where the system reports none: an iPhone web
  /// app is told of no inset (ADR-0034).
  double get unreportedBottomInset;

  factory PlatformCapabilities.current() {
    if (kIsWeb) return const WebCapabilities();
    return defaultTargetPlatform == TargetPlatform.iOS
        ? const IosCapabilities()
        : const AndroidCapabilities();
  }
}

class WebCapabilities implements PlatformCapabilities {
  const WebCapabilities();
  @override
  bool get isWeb => true;
  @override
  bool get canSetBrightness => false;
  @override
  bool get hasBiometrics => false;
  @override
  bool get hasLocalNotifications => false;
  @override
  double get unreportedBottomInset =>
      defaultTargetPlatform == TargetPlatform.iOS ? 24 : 0;
}

class AndroidCapabilities implements PlatformCapabilities {
  const AndroidCapabilities();
  @override
  bool get isWeb => false;
  @override
  bool get canSetBrightness => true;
  @override
  bool get hasBiometrics => true;
  @override
  bool get hasLocalNotifications => true;
  @override
  double get unreportedBottomInset => 0;
}

/// The owner's own iPhone (ADR-0066): nothing native backs these yet.
class IosCapabilities implements PlatformCapabilities {
  const IosCapabilities();
  @override
  bool get isWeb => false;
  @override
  bool get canSetBrightness => false;
  @override
  bool get hasBiometrics => false;
  @override
  bool get hasLocalNotifications => false;
  @override
  double get unreportedBottomInset => 0;
}

final platformCapabilitiesProvider = Provider<PlatformCapabilities>(
  (ref) => PlatformCapabilities.current(),
);
