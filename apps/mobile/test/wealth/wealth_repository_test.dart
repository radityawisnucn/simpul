import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/api_error.dart';
import 'package:simpul/features/wealth/data/wealth_repository.dart';
import 'package:simpul/features/wealth/domain/asset.dart';
import 'package:simpul_api/simpul_api.dart' show SimpulApi;

import '../support/fake_api.dart';
import '../support/wealth_fixtures.dart';

(ApiWealthRepository, FakeAdapter) _repo(Reply reply) {
  final api = SimpulApi(basePathOverride: 'http://api.test', interceptors: []);
  final adapter = FakeAdapter(reply);
  api.dio.httpClientAdapter = adapter;
  return (ApiWealthRepository(api), adapter);
}

Map<String, Object?> _body(RequestOptions r) =>
    (r.data as Map).cast<String, Object?>();

void main() {
  test('list flattens the groups and maps the server figures', () async {
    final (repo, adapter) = _repo(
      (r) async => FakeReply(
        200,
        apiAssetListJson([
          apiAssetJson('a1', 'STOCK'),
          apiAssetJson(
            'a2',
            'DEPOSIT',
            name: 'Deposito Jago',
            symbol: null,
            quantity: '1',
            avg: '7000000',
            price: '7050000',
            maturity: '2027-03-12',
            rate: '4',
            value: 7050000,
            cost: 7000000,
            pnl: 50000,
            pnlPct: '0.7',
          ),
        ]),
      ),
    );

    final assets = await repo.list();

    expect(adapter.requests.single.path, '/assets');
    expect(adapter.requests.single.queryParameters['includeArchived'], false);
    expect(assets.map((a) => a.id), ['a1', 'a2']);
    final stock = assets.first;
    expect(stock.klass, AssetClass.stock);
    expect(stock.quantity, '200');
    expect(stock.shownQuantity, '2');
    expect(stock.valueMinor, 1940000);
    expect(stock.pnlPct, '3.2');
    expect(stock.version, 1);
    final deposit = assets.last;
    expect(deposit.maturityDate, DateTime(2027, 3, 12));
    expect(deposit.interestRatePct, '4');
    expect(deposit.shownQuantity, '1');
  });

  test('create sends decimal strings and no quantity for a deposit', () async {
    final (repo, adapter) = _repo(
      (r) async => FakeReply(201, apiAssetJson('a3', 'DEPOSIT', quantity: '1')),
    );

    await repo.create(
      AssetInput(
        klass: AssetClass.deposit,
        name: 'Deposito',
        avgBuyPrice: '7000000',
        currentPrice: '7050000',
        currency: 'IDR',
        maturityDate: DateTime(2027, 3, 12),
        interestRatePct: '4.5',
      ),
    );

    final sent = adapter.requests.single;
    expect(sent.method, 'POST');
    expect(sent.path, '/assets');
    expect(_body(sent), {
      'assetClass': 'DEPOSIT',
      'name': 'Deposito',
      'avgBuyPrice': '7000000',
      'currentPrice': '7050000',
      'quoteCurrency': 'IDR',
      'maturityDate': '2027-03-12',
      'interestRatePct': '4.5',
    });
  });

  test('create sends shares for a stock and the quote currency', () async {
    final (repo, adapter) = _repo(
      (r) async => FakeReply(201, apiAssetJson('a4', 'STOCK', currency: 'USD')),
    );

    await repo.create(
      const AssetInput(
        klass: AssetClass.stock,
        name: 'Apple',
        symbol: 'AAPL',
        quantity: '200',
        currentPrice: '190.25',
        currency: 'USD',
      ),
    );

    expect(_body(adapter.requests.single), {
      'assetClass': 'STOCK',
      'name': 'Apple',
      'symbol': 'AAPL',
      'quantity': '200',
      'currentPrice': '190.25',
      'quoteCurrency': 'USD',
    });
  });

  test('update sends the version and an empty string to clear', () async {
    final (repo, adapter) = _repo(
      (r) async => FakeReply(200, apiAssetJson('a1', 'STOCK', version: 4)),
    );

    final updated = await repo.update(
      'a1',
      3,
      const AssetPatch(name: 'BCA', symbol: '', avgBuyPrice: '', note: ''),
    );

    final sent = adapter.requests.single;
    expect(sent.method, 'PATCH');
    expect(sent.path, '/assets/a1');
    expect(_body(sent), {
      'version': 3,
      'name': 'BCA',
      'symbol': '',
      'avgBuyPrice': '',
      'note': '',
    });
    expect(updated.version, 4);
  });

  test('a stale version is a VERSION_CONFLICT problem', () async {
    final (repo, _) = _repo(
      (r) async => FakeReply.problem(409, 'VERSION_CONFLICT'),
    );

    await expectLater(
      repo.update('a1', 1, const AssetPatch(name: 'X')),
      throwsA(
        isA<DioException>().having(
          (e) => problemCode(e),
          'code',
          'VERSION_CONFLICT',
        ),
      ),
    );
  });

  test('archive posts to the archive path', () async {
    final (repo, adapter) = _repo((r) async => FakeReply(204));

    await repo.archive('a1');

    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.path, '/assets/a1/archive');
  });

  test('summary asks for the display currency and maps the FX stamp', () async {
    final (repo, adapter) = _repo(
      (r) async => FakeReply(
        200,
        apiSummaryJson(
          currency: 'USD',
          accounts: 34462,
          investments: 99938,
          net: 134400,
          pnl: 2985,
          assets: [
            apiSummaryAssetJson('a1', 'STOCK', 11938, pnl: 369),
            apiSummaryAssetJson('d1', 'DEBT', 5000),
          ],
          fx: {
            'rate': '16789.1234',
            'rateDate': '2026-12-01',
            'rateFetchedAt': '2026-12-02T01:00:00Z',
            'stale': true,
          },
        ),
      ),
    );

    final s = await repo.summary('USD');

    expect(adapter.requests.single.path, '/wealth/summary');
    expect(adapter.requests.single.queryParameters['displayCurrency'], 'USD');
    expect(s.currency, 'USD');
    expect(s.netMinor, 134400);
    expect(s.accountsMinor, 34462);
    expect(s.investmentsMinor, 99938);
    expect(s.pnlMinor, 2985);
    expect(s.pnlPct, '3.1');
    expect(s.valueById, {'a1': 11938, 'd1': 5000});
    expect(s.fx!.rate, '16789.1234');
    expect(s.fx!.rateDate, DateTime(2026, 12, 1));
    expect(s.fx!.stale, isTrue);
  });

  test('a summary that needed no rate has no FX stamp and no PnL', () async {
    final (repo, _) = _repo(
      (r) async => FakeReply(200, apiSummaryJson(pnl: null, fx: null)),
    );

    final s = await repo.summary('IDR');

    expect(s.fx, isNull);
    expect(s.pnlMinor, isNull);
    expect(s.pnlPct, isNull);
  });

  test('FX_UNAVAILABLE reaches the caller as a problem', () async {
    final (repo, _) = _repo(
      (r) async => FakeReply.problem(503, 'FX_UNAVAILABLE'),
    );

    await expectLater(
      repo.summary('USD'),
      throwsA(
        isA<DioException>().having(
          (e) => problemCode(e),
          'code',
          'FX_UNAVAILABLE',
        ),
      ),
    );
  });
}
