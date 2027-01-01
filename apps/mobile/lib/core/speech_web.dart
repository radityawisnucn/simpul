import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'speech.dart';

SpeechInput speechInput() => WebSpeech();

extension type _Recognition(JSObject _) implements JSObject {
  external set lang(String value);
  external set interimResults(bool value);
  external set onresult(JSFunction value);
  external set onerror(JSFunction value);
  external set onend(JSFunction value);
  external void start();
  external void stop();
  external void abort();
}

extension type _ResultEvent(JSObject _) implements JSObject {
  external JSObject get results;
}

extension type _Result(JSObject _) implements JSObject {
  external bool get isFinal;
}

extension type _Alternative(JSObject _) implements JSObject {
  external String get transcript;
}

extension type _ErrorEvent(JSObject _) implements JSObject {
  external String get error;
}

/// The browser's `SpeechRecognition`, where it has one.
class WebSpeech implements SpeechInput {
  _Recognition? _open;
  void Function()? _giveUp;

  JSFunction? get _constructor =>
      (globalContext['SpeechRecognition'] ??
              globalContext['webkitSpeechRecognition'])
          as JSFunction?;

  @override
  Future<bool> available() async => _constructor != null;

  @override
  Future<List<String>> listen(
    List<String> languages, {
    List<String> names = const [],
    void Function(String words)? onHeard,
  }) {
    final constructor = _constructor;
    if (constructor == null) throw const SpeechFailed();
    final done = Completer<List<String>>();
    String? heard;
    void end() {
      if (!done.isCompleted) done.complete([?heard]);
    }

    final recognition = _Recognition(constructor.callAsConstructor<JSObject>())
      // The browser reads one language only.
      ..lang = languages.first
      ..interimResults = true
      ..onresult = (_ResultEvent e) {
        if (done.isCompleted) return;
        // The result list is array-like, not an array: read by index.
        final count = (e.results['length'] as JSNumber).toDartInt;
        final all = [
          for (var i = 0; i < count; i++) e.results['$i'] as _Result,
        ];
        heard = [
          for (final r in all) (r['0'] as _Alternative).transcript.trim(),
        ].join(' ');
        onHeard?.call(heard!);
        if (all.isNotEmpty && all.every((r) => r.isFinal)) end();
      }.toJS
      ..onerror = (_ErrorEvent e) {
        if (done.isCompleted) return;
        if (e.error == 'no-speech' || e.error == 'aborted') {
          end();
        } else {
          done.completeError(const SpeechFailed());
        }
      }.toJS
      ..onend = end.toJS;
    try {
      recognition.start();
    } on Object {
      // The browser throws, e.g. where a page may not use the microphone.
      throw const SpeechFailed();
    }
    _open = recognition;
    _giveUp = end;
    return done.future;
  }

  @override
  void finish() {
    _open?.stop();
    // Safari does not always say that it stopped.
    final giveUp = _giveUp;
    Timer(const Duration(milliseconds: 1500), () => giveUp?.call());
  }

  @override
  void stop() {
    _open?.abort();
    _open = null;
  }
}
