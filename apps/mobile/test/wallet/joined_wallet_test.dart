import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/report/domain/month_report.dart';
import 'package:simpul/features/wealth/domain/asset.dart';
import 'package:simpul/features/wealth/domain/decimal.dart';
import 'package:simpul/features/wealth/domain/money_kind.dart';
import 'package:simpul/features/wealth/presentation/asset_swap_sheet.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_wealth_repository.dart';
import '../support/pump_app.dart';

Asset _coin(String id, String quantity, String price, {String cur = 'IDR'}) =>
    Asset(
      id: id,
      version: 3,
      klass: AssetClass.crypto,
      name: id,
      quantity: quantity,
      currentPrice: price,
      currency: cur,
      priceUpdatedAt: DateTime.utc(2026, 12, 7),
      valueMinor: valueMinor(quantity, price, exponentOf(cur)),
    );

final _btc = _coin('BTC', '0.5', '1000000');
final _sol = _coin('SOL', '2', '50000');

FakeWealthRepository _repo() => FakeWealthRepository(
  assets: [_btc, _sol],
  summaries: {
    'IDR': const WealthSummary(
      currency: 'IDR',
      accountsMinor: 1000000,
      investmentsMinor: 600000,
      debtsMinor: 0,
      netMinor: 1600000,
      valueById: {'BTC': 500000, 'SOL': 100000},
    ),
  },
);

Future<void> _keys(WidgetTester tester, String keys) async {
  for (final k in keys.split('')) {
    await tapId(tester, '${SemanticsIds.swapKeyItem}.$k');
  }
}

/// Dragged to the end, as a thumb does.
Future<void> _swipe(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  final box = tester.getRect(byId(id));
  await tester.dragFrom(
    box.centerLeft + const Offset(34, 0),
    Offset(box.width, 0),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('units', () {
    test('typed one key at a time', () {
      String type(String keys) =>
          keys.split('').fold('', (t, k) => pressUnits(t, k));
      expect(type('05'), '5');
      expect(type(',05'), '0.05');
      expect(type('1,,2'), '1.2');
      expect(type('1,123456789'), '1.12345678');
      expect(pressUnits('0.', 'back'), '0');
      expect(pressUnits('', 'back'), '');
    });

    test('add, subtract and compare are exact', () {
      expect(addDecimal('0.1', '0.2'), '0.3');
      expect(subtractDecimal('1', '0.00000001'), '0.99999999');
      expect(subtractDecimal('2.50', '2.5'), '0');
      expect(compareDecimal('10', '9.9'), greaterThan(0));
      expect(compareDecimal('1.0', '1'), 0);
    });

    test('what a value buys rounds down and crosses the rate', () {
      String? buys(String from, String to, {String? rate, int digits = 8}) =>
          swapQuantity(
            '1',
            '100',
            '7',
            fromCurrency: from,
            toCurrency: to,
            rate: rate,
            digits: digits,
          );
      expect(buys('IDR', 'IDR'), '14.28571428');
      expect(buys('IDR', 'IDR', digits: 0), '14');
      expect(buys('USD', 'IDR', rate: '16000', digits: 0), '228571');
      expect(buys('IDR', 'USD', rate: '10', digits: 2), '1.42');
      expect(buys('IDR', 'USD'), isNull);
      expect(
        swapQuantity('1', '1', '0', fromCurrency: 'IDR', toCurrency: 'IDR'),
        isNull,
      );
    });
  });

  test('net worth leaves kinds out; without a debt it is higher', () {
    const totals = {
      MoneyKind.bank: 100,
      MoneyKind.stock: 40,
      MoneyKind.debt: 30,
    };
    expect(netWithout(110, totals, {}), 110);
    expect(netWithout(110, totals, {MoneyKind.stock}), 70);
    expect(netWithout(110, totals, {MoneyKind.debt}), 140);
  });

  test('a Wallet that needs a rate that is missing gives no totals', () {
    const usd = WalletView(
      id: 'u',
      institutionCode: 'jago',
      institutionName: 'Jago',
      name: 'Dolar',
      currency: 'USD',
      budgeted: false,
      balanceMinor: 1000,
      freeFundsMinor: 0,
    );
    final s = emptySummary('IDR');
    expect(kindTotals([usd], const [], s, null), isNull);
    expect(kindTotals([usd], const [], s, '16000'), {MoneyKind.bank: 160000});
  });

  testWidgets('a swap follows today\'s prices and sends both versions', (
    tester,
  ) async {
    final repo = _repo();
    await signedIn(tester, wealth: repo);
    await tapId(tester, SemanticsIds.navWalletTab);
    await tapId(tester, '${SemanticsIds.walletClassItem}.crypto');
    await tapId(tester, '${SemanticsIds.walletClassSwapButton}.crypto');

    expect(canPress(tester, SemanticsIds.swapReviewButton), isFalse);
    await _keys(tester, '0,1');
    // 0.1 x 1,000,000 buys two at 50,000.
    expect(textIn(SemanticsIds.swapInButton, '2 koin'), findsOneWidget);
    await tapId(tester, SemanticsIds.swapReviewButton);
    await _swipe(tester, SemanticsIds.swapConfirmButton);

    expect(repo.swapped, (from: 'BTC', to: 'SOL', out: '0.1', arrives: '2'));
    expect(byId(SemanticsIds.swapCloseButton), findsNothing);
  });

  testWidgets('more than is held cannot be swapped', (tester) async {
    final repo = _repo();
    await signedIn(tester, wealth: repo);
    await tapId(tester, SemanticsIds.navWalletTab);
    await tapId(tester, '${SemanticsIds.walletClassItem}.crypto');
    await tapId(tester, '${SemanticsIds.walletClassSwapButton}.crypto');
    await _keys(tester, '1');

    expect(byId(SemanticsIds.swapWarningText), findsOneWidget);
    expect(canPress(tester, SemanticsIds.swapReviewButton), isFalse);
  });

  group('selling', () {
    Future<FakeWealthRepository> open(WidgetTester tester) async {
      final repo = _repo();
      await signedIn(tester, wealth: repo);
      await tapId(tester, SemanticsIds.navWalletTab);
      await tapId(tester, '${SemanticsIds.walletClassItem}.crypto');
      await tapId(tester, '${SemanticsIds.walletAssetItem}.BTC');
      await tapId(tester, SemanticsIds.assetSellButton);
      return repo;
    }

    testWidgets('proposes the market value and sends what was received', (
      tester,
    ) async {
      final repo = await open(tester);
      await _keys(tester, '0,1');
      expect(textIn(SemanticsIds.swapInButton, 'Rp 100.000'), findsOneWidget);

      // The exchange kept a little.
      await tapId(tester, SemanticsIds.swapInButton);
      await _keys(tester, '98500');
      await tapId(tester, SemanticsIds.swapReviewButton);
      await _swipe(tester, SemanticsIds.swapConfirmButton);

      final sale = repo.sold.single;
      expect((sale.id, sale.quantity, sale.amount), ('BTC', '0.1', 98500));
      expect(sale.account, 'a1');
      expect(repo.swapped, isNull);
      expect(byId(SemanticsIds.swapCloseButton), findsNothing);
    });

    testWidgets('a retry keeps its key; another amount gets a new one', (
      tester,
    ) async {
      final repo = await open(tester);
      repo.writeError = Exception('timeout');
      await _keys(tester, '0,1');
      await tapId(tester, SemanticsIds.swapReviewButton);
      await _swipe(tester, SemanticsIds.swapConfirmButton);
      await _swipe(tester, SemanticsIds.swapConfirmButton);
      expect(repo.sold, hasLength(2));
      expect(repo.sold[0].key, repo.sold[1].key);

      await tapId(tester, SemanticsIds.swapInButton);
      await _keys(tester, '5');
      await tapId(tester, SemanticsIds.swapReviewButton);
      await _swipe(tester, SemanticsIds.swapConfirmButton);
      expect(repo.sold[2].key, isNot(repo.sold[0].key));
    });

    testWidgets('a sale cannot be turned around into a purchase', (
      tester,
    ) async {
      await open(tester);
      expect(byId(SemanticsIds.swapInButton), findsOneWidget);
      expect(byId(SemanticsIds.swapTurnButton), findsNothing);
    });
  });

  testWidgets('a kind left out on Wallet leaves the total too', (tester) async {
    await signedIn(tester, wealth: _repo());
    await tapId(tester, SemanticsIds.navWalletTab);
    await tapId(tester, SemanticsIds.walletKindsButton);
    await tapId(tester, '${SemanticsIds.walletKindsButton}.custom');
    await tapId(tester, '${SemanticsIds.walletKindsButton}.crypto');
    await tapId(tester, '${SemanticsIds.walletKindsButton}.close');

    expect(byId('${SemanticsIds.walletClassItem}.crypto'), findsNothing);
    // Crypto was all that is not cash.
    expect(find.text('Kas saja'), findsOneWidget);
  });

  testWidgets('Home counts the days picked, and goes back to the period', (
    tester,
  ) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month);
    final (money, _) = await signedIn(
      tester,
      view: serverView.copyWith(
        periodStart: start,
        periodEnd: DateTime(now.year, now.month + 1, 0),
      ),
    );
    money.span = const MonthReport(
      currency: 'IDR',
      inflowMinor: 200000,
      outflowMinor: 50000,
    );
    await tapId(tester, SemanticsIds.homePeriodButton);
    await tapId(tester, '${SemanticsIds.homePeriodPresetItem}.lastMonth');
    await tapId(tester, SemanticsIds.homePeriodApplyButton);

    expect(money.flowAsked.last, (
      DateTime(now.year, now.month - 1),
      DateTime(now.year, now.month, 0),
    ));
    expect(find.text('Rp 50.000'), findsOneWidget);

    await tapId(tester, SemanticsIds.homePeriodButton);
    await tapId(tester, '${SemanticsIds.homePeriodPresetItem}.period');
    await tapId(tester, SemanticsIds.homePeriodApplyButton);
    expect(find.text('Rp 50.000'), findsNothing);
  });

  testWidgets('the calendar takes two taps in either order', (tester) async {
    final now = DateTime.now();
    final last = DateTime(now.year, now.month + 1, 0);
    final (money, _) = await signedIn(
      tester,
      view: serverView.copyWith(
        periodStart: DateTime(now.year, now.month),
        periodEnd: last,
      ),
    );
    String day(int d) =>
        '${SemanticsIds.homePeriodDay}.${now.year}-${'${now.month}'.padLeft(2, '0')}-${'$d'.padLeft(2, '0')}';
    await tapId(tester, SemanticsIds.homePeriodButton);
    await tapId(tester, day(15));
    expect(canPress(tester, SemanticsIds.homePeriodApplyButton), isFalse);
    await tapId(tester, day(3));
    await tapId(tester, SemanticsIds.homePeriodApplyButton);

    expect(money.flowAsked.last, (
      DateTime(now.year, now.month, 3),
      DateTime(now.year, now.month, 15),
    ));
  });
}
