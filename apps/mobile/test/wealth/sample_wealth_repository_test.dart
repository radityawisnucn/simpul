import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/api_error.dart';
import 'package:simpul/features/wealth/data/sample_wealth_repository.dart';
import 'package:simpul/features/wealth/domain/asset.dart';

SampleWealthRepository _repo() => SampleWealthRepository(
  seed: sampleAssets,
  rate: FxRate(idrPerUsd: 16250, asOf: DateTime(2026, 12, 7)),
  now: () => DateTime(2026, 12, 17),
  wallets: () => (currency: 'IDR', totalMinor: 5600000),
);

void main() {
  test('the sample holds a stock, gold and a deposit', () async {
    final assets = await _repo().list();

    expect(assets.map((a) => a.id), ['stock', 'gold', 'deposit']);
    expect(assets.map((a) => a.valueMinor), [1940000, 7250000, 7050000]);
    expect(assets.first.shownQuantity, '2');
    expect(assets.first.pnlPct, '3.2');
    expect(assets[2].maturityDate, DateTime(2027, 3, 12));
  });

  test('the sample summary adds up to the mockup figures', () async {
    final s = await _repo().summary('IDR');

    expect(s.accountsMinor, 5600000);
    expect(s.investmentsMinor, 16240000);
    expect(s.debtsMinor, 0);
    expect(s.netMinor, 21840000);
    expect(s.pnlMinor, 485000);
    expect(s.pnlPct, '3.1');
    expect(s.fx!.rate, '16250');
    expect(s.fx!.rateDate, DateTime(2026, 12, 7));
    expect(s.fx!.stale, isFalse);
  });

  test('the USD summary converts each part and rounds it on its own', () async {
    final s = await _repo().summary('USD');

    expect(s.currency, 'USD');
    expect(s.accountsMinor, 34462);
    expect(s.valueById, {'stock': 11938, 'gold': 44615, 'deposit': 43385});
    expect(s.investmentsMinor, 99938);
    expect(s.netMinor, 134400);
  });

  test(
    'create values a stock in shares and keeps PnL to one decimal',
    () async {
      final repo = _repo();

      final a = await repo.create(
        const AssetInput(
          klass: AssetClass.stock,
          name: 'Telkom',
          symbol: 'TLKM',
          quantity: '300',
          avgBuyPrice: '3000',
          currentPrice: '3100',
          currency: 'IDR',
        ),
      );

      expect(a.valueMinor, 930000);
      expect(a.costMinor, 900000);
      expect(a.pnlMinor, 30000);
      expect(a.pnlPct, '3.3');
      expect(a.version, 1);
      expect(a.priceUpdatedAt, DateTime(2026, 12, 17));
      expect((await repo.list()).last.id, a.id);
    },
  );

  test('a debt subtracts from net worth and has no PnL', () async {
    final repo = _repo();
    await repo.create(
      const AssetInput(
        klass: AssetClass.debt,
        name: 'Cicilan',
        avgBuyPrice: '2000000',
        currentPrice: '1500000',
        currency: 'IDR',
      ),
    );

    final s = await repo.summary('IDR');

    expect(s.debtsMinor, 1500000);
    expect(s.investmentsMinor, 16240000);
    expect(s.netMinor, 21840000 - 1500000);
    expect(s.pnlMinor, 485000);
  });

  test('an asset without a buy price has no cost and no PnL', () async {
    final a = await _repo().create(
      const AssetInput(
        klass: AssetClass.crypto,
        name: 'Bitcoin',
        quantity: '0.5',
        currentPrice: '1000000000',
        currency: 'IDR',
      ),
    );

    expect(a.valueMinor, 500000000);
    expect(a.costMinor, isNull);
    expect(a.pnlMinor, isNull);
    expect(a.pnlPct, isNull);
  });

  test(
    'update bumps the version, revalues and clears with an empty string',
    () async {
      final repo = _repo();

      final a = await repo.update(
        'stock',
        1,
        const AssetPatch(currentPrice: '10000', symbol: ''),
      );

      expect(a.version, 2);
      expect(a.valueMinor, 2000000);
      expect(a.symbol, isNull);
      expect(a.priceUpdatedAt, DateTime(2026, 12, 17));
    },
  );

  test('a stale version is a 409 VERSION_CONFLICT', () async {
    await expectLater(
      _repo().update('stock', 7, const AssetPatch(name: 'X')),
      throwsA(
        isA<DioException>().having(
          (e) => problemCode(e),
          'code',
          'VERSION_CONFLICT',
        ),
      ),
    );
  });

  test('archive takes the asset out of the list and the totals', () async {
    final repo = _repo();

    await repo.archive('gold');

    expect((await repo.list()).map((a) => a.id), ['stock', 'deposit']);
    expect((await repo.summary('IDR')).investmentsMinor, 8990000);
  });
}
