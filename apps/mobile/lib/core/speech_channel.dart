import 'package:flutter/services.dart';

import 'speech.dart';

SpeechInput speechInput() => const ChannelSpeech();

/// Android: the system's recogniser dialog, opened from `MainActivity`.
class ChannelSpeech implements SpeechInput {
  const ChannelSpeech();

  static const channel = MethodChannel('id.simpul.simpul/speech');

  @override
  Future<bool> available() async {
    try {
      return await channel.invokeMethod<bool>('available') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<String?> listen(
    String languageTag, {
    void Function(String words)? onHeard,
  }) async {
    try {
      return await channel.invokeMethod<String>('listen', languageTag);
    } on PlatformException {
      throw const SpeechFailed();
    } on MissingPluginException {
      throw const SpeechFailed();
    }
  }

  /// The system's dialog has its own button for this.
  @override
  void finish() {}

  /// The system's dialog covers the app, so it is closed before the app is.
  @override
  void stop() {}
}
