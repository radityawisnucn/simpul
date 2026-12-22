@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/cards/data/cards_cache.dart';
import 'package:simpul/features/cards/data/cards_cache_web.dart';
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

/// Runs [body] as an async function in the page, for looking into IndexedDB
/// the way an attacker or a bug would.
Future<JSAny?> _js(String body) => globalContext
    .callMethod<JSPromise>('eval'.toJS, '(async () => { $body })()'.toJS)
    .toDart;

const _open = '''
const db = await new Promise((ok, no) => {
  const r = indexedDB.open('simpul_cards', 1);
  r.onsuccess = () => ok(r.result); r.onerror = no;
});
const req = (r) => new Promise((ok, no) => { r.onsuccess = () => ok(r.result); r.onerror = no; });
const store = (m) => db.transaction('kv', m).objectStore('kv');
''';

void main() {
  late CardsCache cache;

  setUp(() async {
    cache = browserCardsCache();
    await cache.clear();
  });

  test('the copy comes back with every field, for the same user', () async {
    await cache.write('u1', [_card]);

    final copy = (await cache.read('u1'))!.single;

    expect(copy.number, '880122764821');
    expect(copy.format, CodeFormat.ean13);
    expect(copy.color, const Color(0xFF3B3EC4));
    expect(await cache.read('u2'), isNull);
  });

  test(
    'the number is not in plain storage, and the key cannot leave',
    () async {
      await cache.write('u1', [_card]);

      final report =
          ((await _js('''
$_open
const blob = await req(store('readonly').get('blob'));
const key = await req(store('readonly').get('key'));
const text = new TextDecoder('latin1').decode(blob);
let exported = true;
try { await crypto.subtle.exportKey('raw', key); } catch (e) { exported = false; }
const web = JSON.stringify(localStorage) + JSON.stringify(sessionStorage);
return [text.includes('880122764821'), web.includes('880122764821'),
        key.extractable, exported].join();
'''))
                  as JSString)
              .toDart;

      expect(report, 'false,false,false,false');
    },
  );

  test('a damaged blob or a lost key is a miss, not an error', () async {
    await cache.write('u1', [_card]);
    await _js('''
$_open
await req(store('readwrite').put(new Uint8Array(40), 'blob'));
''');
    expect(await cache.read('u1'), isNull);

    await cache.write('u1', [_card]);
    await _js('''
$_open
await req(store('readwrite').delete('key'));
''');
    expect(await cache.read('u1'), isNull);
  });

  test('clear deletes the blob and the key', () async {
    await cache.write('u1', [_card]);
    await cache.clear();

    final left =
        ((await _js('''
$_open
return (await req(store('readonly').getAllKeys())).length;
'''))
                as JSNumber)
            .toDartInt;

    expect(left, 0);
    expect(await cache.read('u1'), isNull);
  });

  test('a second write reuses the key', () async {
    await cache.write('u1', [_card]);
    await cache.write('u1', [_card.copyWith(favorite: false)]);

    expect((await cache.read('u1'))!.single.favorite, isFalse);
  });
}
