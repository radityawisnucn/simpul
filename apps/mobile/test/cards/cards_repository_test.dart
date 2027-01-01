import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/api_error.dart';
import 'package:simpul/features/cards/data/cards_repository.dart';
import 'package:simpul/features/cards/domain/member_card.dart';
import 'package:simpul_api/simpul_api.dart';

import '../support/fake_api.dart';

(ApiCardsRepository, FakeAdapter) _repo(Reply reply) {
  final api = SimpulApi(basePathOverride: 'http://api.test', interceptors: []);
  final adapter = FakeAdapter(reply);
  api.dio.httpClientAdapter = adapter;
  return (ApiCardsRepository(api), adapter);
}

Map<String, Object?> _wire(String id, {String? note, bool favorite = false}) =>
    {
      'id': id,
      'name': 'Alfamart',
      'cardNumber': '880122764821',
      'cardNumberLast4': '4821',
      'codeFormat': 'CODE128',
      'color': '#3B3EC4',
      'category': 'SHOPPING',
      'note': note,
      'isFavorite': favorite,
      'sortOrder': 2,
      'createdAt': '2026-12-01T00:00:00Z',
      'updatedAt': '2026-12-01T00:00:00Z',
    };

void main() {
  test('list maps the cards in the order the server sent', () async {
    final (repo, adapter) = _repo(
      (r) async => FakeReply(200, {
        'items': [_wire('a', favorite: true), _wire('b', note: 'Member')],
      }),
    );

    final cards = await repo.list();

    expect([for (final c in cards) c.id], ['a', 'b']);
    expect(cards.first.number, '880122764821');
    expect(cards.last.note, 'Member');
    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, '/cards');
  });

  test('create sends trimmed values, the wire format and #RRGGBB', () async {
    final (repo, adapter) = _repo((r) async => FakeReply(201, _wire('n')));

    final card = await repo.create(
      name: ' Alfamart ',
      number: ' 880122764821 ',
      format: CodeFormat.code39,
      color: const Color(0xFF475569),
      note: '  ',
    );

    expect(card.id, 'n');
    final body = adapter.requests.single.data as Map;
    expect(adapter.requests.single.method, 'POST');
    expect(body['name'], 'Alfamart');
    expect(body['cardNumber'], '880122764821');
    expect(body['codeFormat'], 'CODE39');
    expect(body['color'], '#475569');
    expect(body.containsKey('note'), isFalse);
  });

  test('update sends only what is given, and an empty note as ""', () async {
    final (repo, adapter) = _repo((r) async => FakeReply(200, _wire('a')));

    await repo.update('a', favorite: true);
    await repo.update('a', note: '');
    await repo.update('a', sortOrder: 3, format: CodeFormat.qr);

    final bodies = [
      for (final r in adapter.requests) jsonDecode(jsonEncode(r.data)),
    ];
    expect(adapter.requests.first.method, 'PATCH');
    expect(adapter.requests.first.path, '/cards/a');
    expect(bodies[0], {'isFavorite': true});
    expect(bodies[1], {'note': ''});
    expect(bodies[2], {'sortOrder': 3, 'codeFormat': 'QR'});
  });

  test('delete calls DELETE /cards/{id}', () async {
    final (repo, adapter) = _repo((r) async => FakeReply(204));
    await repo.delete('a');
    expect(adapter.requests.single.method, 'DELETE');
    expect(adapter.requests.single.path, '/cards/a');
  });

  test('the server problem keeps its code and its field errors', () async {
    final (repo, _) = _repo(
      (r) async => FakeReply(400, {
        'status': 400,
        'code': 'VALIDATION_FAILED',
        'title': 'x',
        'errors': [
          {'field': 'cardNumber', 'code': 'INVALID'},
        ],
      }),
    );

    await expectLater(
      repo.create(
        name: 'x',
        number: '1',
        format: CodeFormat.ean13,
        color: const Color(0xFF475569),
      ),
      throwsA(
        isA<DioException>()
            .having((e) => problemCode(e), 'code', 'VALIDATION_FAILED')
            .having((e) => fieldErrors(e), 'fields', {'cardNumber': 'INVALID'}),
      ),
    );
  });
}
