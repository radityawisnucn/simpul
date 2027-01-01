import 'package:flutter/services.dart';

import 'speech.dart';

SpeechInput speechInput() => const ChannelSpeech();

/// Android: the system's recogniser dialog, opened from `MainActivity`. iOS:
/// Apple's recogniser in `SpeechChannel.swift`, which has no screen of its own
/// and tells the words so far.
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
  Future<List<String>> listen(
    List<String> languages, {
    List<String> names = const [],
    void Function(String words)? onHeard,
  }) async {
    channel.setMethodCallHandler((call) async {
      if (call.method == 'heard') onHeard?.call(call.arguments as String);
    });
    try {
      return await channel.invokeListMethod<String>('listen', {
            'languages': languages,
            'names': names,
          }) ??
          const [];
    } on PlatformException {
      throw const SpeechFailed();
    } on MissingPluginException {
      throw const SpeechFailed();
    }
  }

  /// Android's dialog has its own button for this and answers to neither.
  @override
  void finish() => _tell('finish');

  @override
  void stop() => _tell('stop');

  Future<void> _tell(String method) async {
    try {
      await channel.invokeMethod<void>(method);
    } on MissingPluginException {
      // Nothing to end.
    }
  }
}
