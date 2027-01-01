import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'speech_channel.dart'
    if (dart.library.js_interop) 'speech_web.dart'
    as platform;

/// The phone's or browser's own speech recogniser (ADR-0031). The app gets
/// text and never the audio.
abstract interface class SpeechInput {
  Future<bool> available();

  /// What was said, the likeliest reading first; empty when the user closed
  /// the recogniser or said nothing. Throws [SpeechFailed] when it could not
  /// listen. A recogniser knows one language at a time: it listens in the
  /// first of [languages] and, where it can, reads the same words in the
  /// others too, so a sentence in both has a reading for either (ADR-0076).
  /// [names] are words it should expect. [onHeard] gets the words so far,
  /// where the recogniser tells them (iOS and the web).
  Future<List<String>> listen(
    List<String> languages, {
    List<String> names = const [],
    void Function(String words)? onHeard,
  });

  /// The user is done speaking: [listen] answers with what was heard.
  void finish();

  /// Ends a [listen] nobody waits for any more.
  void stop();
}

class SpeechFailed implements Exception {
  const SpeechFailed();
}

/// Both languages people mix here. Indonesian goes first for whoever keeps
/// rupiah, also with the app in English: its recogniser knows English shop
/// names, the English one no Indonesian.
List<String> speechLanguages(String localeName, {required String currency}) =>
    localeName == 'id' || currency == 'IDR'
    ? const ['id-ID', 'en-US']
    : const ['en-US', 'id-ID'];

final speechProvider = Provider<SpeechInput>((ref) => platform.speechInput());

final speechAvailableProvider = FutureProvider<bool>(
  (ref) => ref.watch(speechProvider).available(),
);
