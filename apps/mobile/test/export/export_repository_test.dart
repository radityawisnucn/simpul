import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/export/data/export_repository.dart';
import 'package:simpul_api/simpul_api.dart';

import '../support/fake_api.dart';

(ApiExportRepository, FakeAdapter) _repo(Reply reply) {
  final api = SimpulApi(basePathOverride: 'http://api.test', interceptors: []);
  final adapter = FakeAdapter(reply);
  api.dio.httpClientAdapter = adapter;
  return (ApiExportRepository(api), adapter);
}

void main() {
  test('journalsCsv reads the file with the name the server gave', () async {
    final (repo, adapter) = _repo(
      (_) async => FakeReply(200, 'journal_id,note\nj1,Kopi é\n', {
        'content-disposition': [
          'attachment; filename="simpul-journals-2026-12-22.csv"',
        ],
      }),
    );

    final file = await repo.journalsCsv();

    expect(adapter.requests.single.path, '/export/journals.csv');
    expect(file.name, 'simpul-journals-2026-12-22.csv');
    expect(utf8.decode(file.bytes), 'journal_id,note\nj1,Kopi é\n');
  });

  test('without a file name it still gets a .csv name', () async {
    final (repo, _) = _repo((_) async => FakeReply(200, 'journal_id\n'));

    expect((await repo.journalsCsv()).name, 'simpul-journals.csv');
  });
}
