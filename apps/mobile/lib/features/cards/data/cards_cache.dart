import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/platform_capabilities.dart';
import '../domain/member_card.dart';
import 'cards_cache_io.dart'
    if (dart.library.js_interop) 'cards_cache_web.dart';

/// The last list the server sent, for opening cards without a connection
/// (FR-CRD-02). It holds card numbers, so an implementation must keep them
/// encrypted at rest (ADR-0025). One user's copy at a time.
abstract interface class CardsCache {
  /// The copy of [userId], or null: none, or somebody else's.
  Future<List<MemberCard>?> read(String userId);
  Future<void> write(String userId, List<MemberCard> cards);
  Future<void> clear();
}

Map<String, Object?> _toJson(MemberCard c) => {
  'id': c.id,
  'name': c.name,
  'note': c.note,
  'number': c.number,
  'format': c.format.name,
  'color': hexOf(c.color),
  'favorite': c.favorite,
  'sortOrder': c.sortOrder,
  'category': c.category.name,
};

MemberCard _fromJson(Map<String, Object?> j) => MemberCard(
  id: j['id']! as String,
  name: j['name']! as String,
  note: j['note'] as String?,
  number: j['number']! as String,
  format: CodeFormat.values.byName(j['format']! as String),
  color: colorOfHex(j['color']! as String),
  favorite: j['favorite']! as bool,
  sortOrder: j['sortOrder']! as int,
  // A copy from before categories has none.
  category:
      CardCategory.values.asNameMap()[j['category']] ?? CardCategory.other,
);

/// Where the JSON text of the copy is kept; the store owns the encryption and
/// may bind the blob to [userId] (the web store does).
abstract interface class CardsBlobStore {
  Future<String?> read(String userId);
  Future<void> write(String userId, String json);
  Future<void> clear();
}

/// The list as one JSON entry in a [CardsBlobStore].
class StoredCardsCache implements CardsCache {
  const StoredCardsCache(this._blob);

  final CardsBlobStore _blob;

  @override
  Future<List<MemberCard>?> read(String userId) async {
    final raw = await _blob.read(userId);
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map<String, Object?>;
      if (j['userId'] != userId) return null;
      return [
        for (final c in j['cards']! as List)
          _fromJson(c as Map<String, Object?>),
      ];
    } on Object {
      // A copy that cannot be read is no copy.
      return null;
    }
  }

  @override
  Future<void> write(String userId, List<MemberCard> cards) => _blob.write(
    userId,
    jsonEncode({'userId': userId, 'cards': cards.map(_toJson).toList()}),
  );

  @override
  Future<void> clear() => _blob.clear();
}

/// Android: one entry in the Keystore-backed secure storage.
class SecureCardsCache extends StoredCardsCache {
  const SecureCardsCache() : super(const _SecureBlob());
}

class _SecureBlob implements CardsBlobStore {
  const _SecureBlob();

  static const _key = 'cards_cache';
  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read(String userId) => _storage.read(key: _key);

  @override
  Future<void> write(String userId, String json) =>
      _storage.write(key: _key, value: json);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// Nothing is kept: the fallback where no store exists (not a browser, or no
/// IndexedDB). `flutter_secure_storage` on the web would keep its key beside
/// the data, so the PWA has its own store (ADR-0025).
class NoCardsCache implements CardsCache {
  const NoCardsCache();

  @override
  Future<List<MemberCard>?> read(String userId) async => null;

  @override
  Future<void> write(String userId, List<MemberCard> cards) async {}

  @override
  Future<void> clear() async {}
}

final cardsCacheProvider = Provider<CardsCache>(
  (ref) => ref.watch(platformCapabilitiesProvider).isWeb
      ? browserCardsCache()
      : const SecureCardsCache(),
);
