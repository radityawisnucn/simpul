import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/fx/data/fx_repository.dart';
import 'package:simpul_api/simpul_api.dart' show SimpulApi;

import '../support/fake_api.dart';

(ApiFxRepository, FakeAdapter) _repo(Reply reply) {
  final api = SimpulApi(basePathOverride: 'http://api.test', interceptors: []);
  final adapter = FakeAdapter(reply);
  api.dio.httpClientAdapter = adapter;
  return (ApiFxRepository(api), adapter);
}

void main() {
  test('latest maps the answer', () async {
    final (repo, adapter) = _repo(
      (_) async => FakeReply(200, {
        'base': 'USD',
        'quote': 'IDR',
        'rate': '16789.1234',
        'rateDate': '2026-12-18',
        'source': 'frankfurter-ecb',
        'fetchedAt': '2026-12-18T17:30:00Z',
        'stale': true,
      }),
    );

    final fx = (await repo.latest())!;

    expect(adapter.requests.single.path, '/fx/latest');
    expect(fx.rate, '16789.1234');
    expect(fx.rateDate, DateTime(2026, 12, 18));
    expect(fx.stale, isTrue);
  });

  test('latest is null while the server holds no rate', () async {
    final (repo, _) = _repo(
      (_) async => FakeReply.problem(503, 'FX_UNAVAILABLE'),
    );

    expect(await repo.latest(), isNull);
  });

  test('latest rethrows any other failure', () async {
    final (repo, _) = _repo((_) async => FakeReply.problem(500, 'INTERNAL'));

    await expectLater(repo.latest(), throwsA(isA<DioException>()));
  });

  test('the sample answers the rate of the demo', () async {
    final fx = (await const SampleFxRepository().latest())!;

    expect(fx.rate, '16250');
    expect(fx.stale, isFalse);
  });
}
