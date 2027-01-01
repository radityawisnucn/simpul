import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/services.dart';

import 'sound.dart';

SoundPlayer soundPlayer() => WebSound();

extension type _Audio(JSObject _) implements JSObject {
  external String get state;
  external JSObject get destination;
  external JSPromise<JSAny?> resume();
  external JSPromise<JSObject> decodeAudioData(JSArrayBuffer data);
  external _Source createBufferSource();
}

extension type _Source(JSObject _) implements JSObject {
  external set buffer(JSObject value);
  external _Param get playbackRate;
  external void connect(JSObject to);
  external void start();
}

extension type _Param(JSObject _) implements JSObject {
  external set value(double value);
}

/// Web Audio, which an iPhone mutes with its silent switch.
class WebSound implements SoundPlayer {
  _Audio? _audio;
  final _buffers = <String, Future<JSObject>>{};

  @override
  void prepare(String asset) {
    try {
      final audio = _audio ??= _open();
      // Must run inside the touch itself, so nothing is awaited before it.
      if (audio != null && audio.state != 'running') {
        audio.resume().toDart.ignore();
      }
      if (audio != null) _load(audio, asset).ignore();
    } on Object {
      return;
    }
  }

  _Audio? _open() {
    final make =
        (globalContext['AudioContext'] ?? globalContext['webkitAudioContext'])
            as JSFunction?;
    return make == null ? null : _Audio(make.callAsConstructor<JSObject>());
  }

  Future<JSObject> _load(_Audio audio, String asset) =>
      _buffers[asset] ??= () async {
        final data = await rootBundle.load(asset);
        final bytes = Uint8List.fromList(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        return audio.decodeAudioData(bytes.buffer.toJS).toDart;
      }();

  @override
  Future<void> play(String asset, {double rate = 1}) async {
    try {
      final audio = _audio;
      // Never touched: the browser would keep the sound for a later tap.
      if (audio == null || audio.state != 'running') return;
      final buffer = await _load(audio, asset);
      final source = audio.createBufferSource()..buffer = buffer;
      source
        ..playbackRate.value = rate
        ..connect(audio.destination)
        ..start();
    } on Object {
      return;
    }
  }
}
