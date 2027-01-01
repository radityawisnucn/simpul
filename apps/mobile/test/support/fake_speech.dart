import 'dart:async';

import 'package:simpul/core/speech.dart';

/// Says [line], or one of [lines], or fails when [fails].
class FakeSpeech implements SpeechInput {
  FakeSpeech({
    this.line,
    this.lines,
    this.exists = true,
    this.fails = false,
    this.waits = false,
  });

  final String? line;

  /// What it may have been, the likeliest first.
  final List<String>? lines;
  List<String> get _said => lines ?? [?line];

  /// The languages and names of the last [listen].
  (List<String>, List<String>)? asked;
  final bool exists;
  final bool fails;

  /// Listens until [stop].
  final bool waits;
  var stops = 0;

  /// The words so far, as the web's recogniser tells them.
  void Function(String words)? say;
  Completer<List<String>>? _open;

  @override
  Future<bool> available() async => exists;

  @override
  Future<List<String>> listen(
    List<String> languages, {
    List<String> names = const [],
    void Function(String words)? onHeard,
  }) async {
    say = onHeard;
    asked = (languages, names);
    if (fails) throw const SpeechFailed();
    return waits ? (_open = Completer()).future : _said;
  }

  @override
  void finish() {
    _open?.complete(_said);
    _open = null;
  }

  @override
  void stop() {
    stops++;
    _open?.complete(const []);
    _open = null;
  }
}
