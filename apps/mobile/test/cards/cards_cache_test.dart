import 'package:flutter/painting.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/cards/data/cards_cache.dart';
import 'package:simpul/features/cards/domain/member_card.dart';

const _card = MemberCard(
  id: 'a',
  name: 'Alfamart',
  note: 'Member',
  number: '880122764821',
  format: CodeFormat.ean13,
  color: Color(0xFF3B3EC4),
  favorite: true,
  sortOrder: 4,
);

class _MemoryBlob implements CardsBlobStore {
  String? raw;
  final seenUsers = <String>[];

  @override
  Future<String?> read(String userId) async {
    seenUsers.add(userId);
    return raw;
  }

  @override
  Future<void> write(String userId, String json) async {
    seenUsers.add(userId);
    raw = json;
  }

  @override
  Future<void> clear() async => raw = null;
}

void main() {
  group('StoredCardsCache over a blob store', () {
    late _MemoryBlob blob;
    late StoredCardsCache cache;

    setUp(() {
      blob = _MemoryBlob();
      cache = StoredCardsCache(blob);
    });

    test('the copy comes back for the same user only', () async {
      await cache.write('u1', [_card]);

      final copy = (await cache.read('u1'))!;
      expect(copy.single.number, '880122764821');
      expect(copy.single.format, CodeFormat.ean13);
      expect(await cache.read('u2'), isNull);
    });

    test('the store is told whose copy it is, for binding the blob', () async {
      await cache.write('u1', [_card]);
      await cache.read('u2');
      expect(blob.seenUsers, ['u1', 'u2']);
    });

    test('a copy that cannot be read is no copy', () async {
      blob.raw = '{not json';
      expect(await cache.read('u1'), isNull);
      blob.raw = '{"userId":"u1","cards":[{"id":1}]}';
      expect(await cache.read('u1'), isNull);
    });

    test('clear empties the store', () async {
      await cache.write('u1', [_card]);
      await cache.clear();
      expect(blob.raw, isNull);
      expect(await cache.read('u1'), isNull);
    });
  });

  late Map<String, String> stored;

  setUp(() {
    stored = {};
    FlutterSecureStorage.setMockInitialValues(stored);
  });

  test('the copy comes back with every field, for the same user', () async {
    const cache = SecureCardsCache();
    await cache.write('u1', [_card, _card.copyWith(favorite: false)]);

    final copy = (await cache.read('u1'))!;

    expect(copy, hasLength(2));
    expect(copy.first.name, 'Alfamart');
    expect(copy.first.note, 'Member');
    expect(copy.first.number, '880122764821');
    expect(copy.first.format, CodeFormat.ean13);
    expect(copy.first.color, const Color(0xFF3B3EC4));
    expect((copy.first.favorite, copy.first.sortOrder), (true, 4));
    expect(copy.last.favorite, isFalse);
  });

  test('another user gets nothing', () async {
    const cache = SecureCardsCache();
    await cache.write('u1', [_card]);
    expect(await cache.read('u2'), isNull);
  });

  test('clear removes the copy', () async {
    const cache = SecureCardsCache();
    await cache.write('u1', [_card]);
    await cache.clear();
    expect(await cache.read('u1'), isNull);
    expect(stored, isEmpty);
  });

  test('a copy that cannot be read is no copy', () async {
    stored['cards_cache'] = '{not json';
    expect(await const SecureCardsCache().read('u1'), isNull);
    stored['cards_cache'] = '{"userId":"u1","cards":[{"id":1}]}';
    expect(await const SecureCardsCache().read('u1'), isNull);
  });

  test('the web build keeps nothing', () async {
    const cache = NoCardsCache();
    await cache.write('u1', [_card]);
    expect(await cache.read('u1'), isNull);
  });
}
