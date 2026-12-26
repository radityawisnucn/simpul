import 'dart:async';

import 'package:simpul/core/speech.dart';

/// Says [line], or fails when [fails].
class FakeSpeech implements SpeechInput {
  FakeSpeech({
    this.line,
    this.exists = true,
    this.fails = false,
    this.waits = false,
  });

  final String? line;
  final bool exists;
  final bool fails;

  /// Listens until [stop].
  final bool waits;
  var stops = 0;

  /// The words so far, as the web's recogniser tells them.
  void Function(String words)? say;
  Completer<String?>? _open;

  @override
  Future<bool> available() async => exists;

  @override
  Future<String?> listen(
    String languageTag, {
    void Function(String words)? onHeard,
  }) async {
    say = onHeard;
    if (fails) throw const SpeechFailed();
    return waits ? (_open = Completer()).future : line;
  }

  @override
  void finish() {
    _open?.complete(line);
    _open = null;
  }

  @override
  void stop() {
    stops++;
    _open?.complete(null);
    _open = null;
  }
}
