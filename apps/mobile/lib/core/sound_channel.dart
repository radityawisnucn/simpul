import 'package:flutter/services.dart';

import 'sound.dart';

SoundPlayer soundPlayer() => const ChannelSound();

/// Android: a `SoundPool` in `MainActivity`.
class ChannelSound implements SoundPlayer {
  const ChannelSound();

  static const channel = MethodChannel('id.simpul.simpul/sound');

  Future<void> _call(String method, Object arguments) async {
    try {
      await channel.invokeMethod<void>(method, arguments);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

  @override
  void prepare(String asset) => _call('prepare', {'asset': asset});

  @override
  Future<void> play(String asset, {double rate = 1}) =>
      _call('play', {'asset': asset, 'rate': rate});
}
