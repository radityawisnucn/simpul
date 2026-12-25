import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'speech_channel.dart'
    if (dart.library.js_interop) 'speech_web.dart'
    as platform;

/// The phone's or browser's own speech recogniser (ADR-0031). The app gets
/// text and never the audio.
abstract interface class SpeechInput {
  Future<bool> available();

  /// What was said, or null when the user closed the recogniser or said
  /// nothing. Throws [SpeechFailed] when it could not listen.
  Future<String?> listen(String languageTag);

  /// Ends a [listen] nobody waits for any more.
  void stop();
}

class SpeechFailed implements Exception {
  const SpeechFailed();
}

final speechProvider = Provider<SpeechInput>((ref) => platform.speechInput());

final speechAvailableProvider = FutureProvider<bool>(
  (ref) => ref.watch(speechProvider).available(),
);
