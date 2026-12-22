import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:math';
import 'dart:typed_data';

import 'cards_cache.dart';

/// The PWA copy (ADR-0025): AES-GCM blob in IndexedDB, sealed with a
/// non-extractable `CryptoKey` that lives in the same database, so script on
/// the page can use the key but never read it out. Any failure (no IndexedDB
/// in private mode, no `crypto.subtle`, a lost key, a damaged blob) is a cache
/// miss, never an error in the UI.
CardsCache browserCardsCache() => StoredCardsCache(IdbCardsBlob());

@JS('indexedDB')
external _IdbFactory? get _indexedDb;

@JS('crypto.subtle')
external _Subtle? get _subtle;

extension type _Request._(JSObject _) implements JSObject {
  external JSAny? get result;
  external set onsuccess(JSFunction f);
  external set onerror(JSFunction f);
  external set onupgradeneeded(JSFunction f);
}

extension type _IdbFactory._(JSObject _) implements JSObject {
  external _Request open(String name, int version);
}

extension type _Db._(JSObject _) implements JSObject {
  external _Tx transaction(String store, String mode);
  external _Store createObjectStore(String name);
  external void close();
}

extension type _Tx._(JSObject _) implements JSObject {
  external _Store objectStore(String name);
}

extension type _Store._(JSObject _) implements JSObject {
  external _Request get(String key);
  external _Request put(JSAny value, String key);
  external _Request delete(String key);
}

extension type _Subtle._(JSObject _) implements JSObject {
  external JSPromise<JSAny> generateKey(
    _KeyParams algo,
    bool extractable,
    JSArray<JSString> usages,
  );
  external JSPromise<JSArrayBuffer> encrypt(
    _GcmParams algo,
    JSAny key,
    JSUint8Array data,
  );
  external JSPromise<JSArrayBuffer> decrypt(
    _GcmParams algo,
    JSAny key,
    JSUint8Array data,
  );
}

extension type _KeyParams._(JSObject _) implements JSObject {
  external factory _KeyParams({String name, int length});
}

extension type _GcmParams._(JSObject _) implements JSObject {
  external factory _GcmParams({
    String name,
    JSUint8Array iv,
    JSUint8Array additionalData,
  });
}

Future<JSAny?> _done(_Request r) {
  final c = Completer<JSAny?>();
  r.onsuccess = ((JSAny _) => c.complete(r.result)).toJS;
  r.onerror = ((JSAny _) => c.completeError(StateError('indexeddb'))).toJS;
  return c.future;
}

class IdbCardsBlob implements CardsBlobStore {
  static const _dbName = 'simpul_cards';
  static const _store = 'kv';
  static const _keyId = 'key';
  static const _blobId = 'blob';
  static const _ivLength = 12;

  Future<_Db> _open() async {
    final factory = _indexedDb;
    if (factory == null) throw StateError('no indexeddb');
    final req = factory.open(_dbName, 1);
    req.onupgradeneeded = ((JSAny _) {
      (req.result! as _Db).createObjectStore(_store);
    }).toJS;
    return (await _done(req))! as _Db;
  }

  Future<T> _withStore<T>(
    String mode,
    Future<T> Function(_Store s) body,
  ) async {
    final db = await _open();
    try {
      return await body(db.transaction(_store, mode).objectStore(_store));
    } finally {
      db.close();
    }
  }

  // One run at a time, so overlapping writes cannot leave a key and a blob
  // that do not belong together (a second tab is healed on read).
  static Future<void> _tail = Future.value();

  Future<T> _serial<T>(Future<T> Function() body) {
    final run = _tail.then((_) => body());
    _tail = run.then((_) {}, onError: (_) {});
    return run;
  }

  /// The user id goes in as additional data: a blob made for one user does not
  /// open for another, whatever its JSON says.
  _GcmParams _params(Uint8List iv, String userId) => _GcmParams(
    name: 'AES-GCM',
    iv: iv.toJS,
    additionalData: Uint8List.fromList(utf8.encode(userId)).toJS,
  );

  @override
  Future<String?> read(String userId) => _serial(() async {
    try {
      final subtle = _subtle;
      if (subtle == null) return null;
      final (key, blob) = await _withStore('readonly', (s) async {
        return (await _done(s.get(_keyId)), await _done(s.get(_blobId)));
      });
      if (key == null || blob == null) return null;
      final bytes = (blob as JSUint8Array).toDart;
      final iv = Uint8List.sublistView(bytes, 0, _ivLength);
      final plain = await subtle
          .decrypt(_params(iv, userId), key, bytes.sublist(_ivLength).toJS)
          .toDart;
      return utf8.decode(plain.toDart.asUint8List());
    } on Object {
      // A key that opens nothing is never replaced by a failing read.
      await _drop();
      return null;
    }
  });

  @override
  Future<void> write(String userId, String json) => _serial(() async {
    try {
      final subtle = _subtle;
      if (subtle == null) return;
      final stored = await _withStore('readonly', (s) => _done(s.get(_keyId)));
      final key = stored ?? await _newKey(subtle);
      final random = Random.secure();
      final iv = Uint8List.fromList([
        for (var i = 0; i < _ivLength; i++) random.nextInt(256),
      ]);
      final sealed =
          (await subtle
                  .encrypt(
                    _params(iv, userId),
                    key,
                    Uint8List.fromList(utf8.encode(json)).toJS,
                  )
                  .toDart)
              .toDart
              .asUint8List();
      await _withStore(
        'readwrite',
        (s) => _done(s.put(Uint8List.fromList(iv + sealed).toJS, _blobId)),
      );
    } on Object {
      // Key and blob may not match: drop both so the next write starts clean.
      await _drop();
    }
  });

  /// Generates a key and keeps it unless another run stored one first.
  Future<JSAny> _newKey(_Subtle subtle) async {
    final fresh = await subtle
        .generateKey(
          _KeyParams(name: 'AES-GCM', length: 256),
          false,
          ['encrypt'.toJS, 'decrypt'.toJS].toJS,
        )
        .toDart;
    return _withStore('readwrite', (s) async {
      final current = await _done(s.get(_keyId));
      if (current != null) return current;
      await _done(s.put(fresh, _keyId));
      return fresh;
    });
  }

  Future<void> _drop() async {
    try {
      await _withStore('readwrite', (s) async {
        await _done(s.delete(_blobId));
        await _done(s.delete(_keyId));
      });
    } on Object {
      // Nothing to wipe where nothing could be written.
    }
  }

  @override
  Future<void> clear() => _serial(_drop);
}
