import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'platform_capabilities.dart';

/// The brightness of this app's window only, never the system setting: the
/// card code scans better on a bright screen (FR-CRD-04).
abstract interface class ScreenBrightness {
  Future<void> setMax();

  /// Back to whatever the system says.
  Future<void> restore();
}

/// Android: a window flag set from `MainActivity`. It needs no permission.
class ChannelScreenBrightness implements ScreenBrightness {
  const ChannelScreenBrightness();

  static const channel = MethodChannel('id.simpul.simpul/brightness');

  // Brightness is a courtesy: a failure must not stop the card from opening.
  Future<void> _call(String method) async {
    try {
      await channel.invokeMethod<void>(method);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

  @override
  Future<void> setMax() => _call('setMax');

  @override
  Future<void> restore() => _call('restore');
}

class NoScreenBrightness implements ScreenBrightness {
  const NoScreenBrightness();

  @override
  Future<void> setMax() async {}

  @override
  Future<void> restore() async {}
}

final screenBrightnessProvider = Provider<ScreenBrightness>(
  (ref) => ref.watch(platformCapabilitiesProvider).canSetBrightness
      ? const ChannelScreenBrightness()
      : const NoScreenBrightness(),
);
