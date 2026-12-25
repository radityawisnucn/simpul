import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'speech.dart';

SpeechInput speechInput() => WebSpeech();

extension type _Recognition(JSObject _) implements JSObject {
  external set lang(String value);
  external set onresult(JSFunction value);
  external set onerror(JSFunction value);
  external set onend(JSFunction value);
  external void start();
  external void abort();
}

extension type _ResultEvent(JSObject _) implements JSObject {
  external JSObject get results;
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

  JSFunction? get _constructor =>
      (globalContext['SpeechRecognition'] ??
              globalContext['webkitSpeechRecognition'])
          as JSFunction?;

  @override
  Future<bool> available() async => _constructor != null;

  @override
  Future<String?> listen(String languageTag) {
    final constructor = _constructor;
    if (constructor == null) throw const SpeechFailed();
    final done = Completer<String?>();
    final recognition = _Recognition(constructor.callAsConstructor<JSObject>())
      ..lang = languageTag
      ..onresult = (_ResultEvent e) {
        if (done.isCompleted) return;
        // The result list is array-like, not an array: read by index.
        final first = e.results['0'] as JSObject?;
        final best = first?['0'] as _Alternative?;
        done.complete(best?.transcript);
      }.toJS
      ..onerror = (_ErrorEvent e) {
        if (done.isCompleted) return;
        if (e.error == 'no-speech' || e.error == 'aborted') {
          done.complete(null);
        } else {
          done.completeError(const SpeechFailed());
        }
      }.toJS
      ..onend = () {
        if (!done.isCompleted) done.complete(null);
      }.toJS;
    try {
      recognition.start();
    } on Object {
      // The browser throws, e.g. where a page may not use the microphone.
      throw const SpeechFailed();
    }
    _open = recognition;
    return done.future;
  }

  @override
  void stop() {
    _open?.abort();
    _open = null;
  }
}
