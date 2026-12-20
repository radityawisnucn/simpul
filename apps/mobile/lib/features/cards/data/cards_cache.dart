import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/platform_capabilities.dart';
import '../domain/member_card.dart';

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
);

/// Android: one entry in the Keystore-backed secure storage.
class SecureCardsCache implements CardsCache {
  const SecureCardsCache([this._storage = const FlutterSecureStorage()]);

  static const _key = 'cards_cache';
  final FlutterSecureStorage _storage;

  @override
  Future<List<MemberCard>?> read(String userId) async {
    final raw = await _storage.read(key: _key);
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
  Future<void> write(String userId, List<MemberCard> cards) => _storage.write(
    key: _key,
    value: jsonEncode({'userId': userId, 'cards': cards.map(_toJson).toList()}),
  );

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// Web: nothing is kept. `flutter_secure_storage` on the web keeps its key in
/// the same browser storage as the data, so it would not protect a number;
/// the PWA waits for its own store (ADR-0025).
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
      ? const NoCardsCache()
      : const SecureCardsCache(),
);
