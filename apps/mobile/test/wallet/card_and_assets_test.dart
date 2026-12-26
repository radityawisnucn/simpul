import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/wealth/domain/asset.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_wealth_repository.dart';
import '../support/pump_app.dart';

String _design(String id) => '${SemanticsIds.cardEditDesignItem}.$id';

Asset _asset(String id, AssetClass klass, int value) => Asset(
  id: id,
  version: 1,
  klass: klass,
  name: id,
  quantity: '1',
  currentPrice: '$value',
  currency: 'IDR',
  priceUpdatedAt: DateTime.utc(2026, 12, 7),
  valueMinor: value,
);

const _stock = '${SemanticsIds.walletClassItem}.stock';
const _item = SemanticsIds.walletAssetItem;

/// BBCA is worth 3 million, TLKM 1 million; further [stocks] nothing.
FakeWealthRepository _wealth({int stocks = 2}) => FakeWealthRepository(
  assets: [
    _asset('BBCA', AssetClass.stock, 3000000),
    _asset('TLKM', AssetClass.stock, 1000000),
    for (var i = 2; i < stocks; i++) _asset('S$i', AssetClass.stock, 0),
    _asset('KPR', AssetClass.debt, 2000000),
  ],
  summaries: {
    'IDR': WealthSummary(
      currency: 'IDR',
      accountsMinor: 6000000,
      investmentsMinor: 4000000,
      debtsMinor: 2000000,
      netMinor: 8000000,
      valueById: {
        'BBCA': 3000000,
        'TLKM': 1000000,
        'KPR': 2000000,
        for (var i = 2; i < stocks; i++) 'S$i': 0,
      },
    ),
  },
);

void main() {
  testWidgets('a picked card design is saved, an unchanged one is not', (
    tester,
  ) async {
    final (money, _) = await signedIn(
      tester,
      art: const ['jago-card-landscape', 'jago-kk-hitam'],
    );
    await tapId(tester, SemanticsIds.navWalletTab);
    await tapId(tester, '${SemanticsIds.walletCardItem}.a1');
    await tapId(tester, SemanticsIds.walletMenuButton);
    await tapId(tester, SemanticsIds.walletDesignButton);

    expect(canPress(tester, SemanticsIds.cardEditSaveButton), isFalse);
    await tapId(tester, _design('jago-kk-hitam'));
    await tapId(tester, SemanticsIds.cardEditSaveButton);

    expect(money.calls.single.method, 'setCardDesign');
    expect(money.calls.single.args, {
      'id': 'a1',
      'design': 'jago-kk-hitam',
      'color': null,
    });
  });

  testWidgets('without art the plain card takes a colour', (tester) async {
    final (money, _) = await signedIn(tester);
    await tapId(tester, SemanticsIds.navWalletTab);
    await tapId(tester, '${SemanticsIds.walletCardItem}.a1');
    await tapId(tester, SemanticsIds.walletMenuButton);
    await tapId(tester, SemanticsIds.walletDesignButton);
    await tapId(tester, '${SemanticsIds.cardEditColorItem}.0F766E');
    await tapId(tester, SemanticsIds.cardEditSaveButton);

    expect(money.calls.single.args['color'], '#0F766E');
  });

  testWidgets('one group is open at a time; its cards lie on the page', (
    tester,
  ) async {
    await signedIn(tester, wealth: _wealth());
    await tapId(tester, SemanticsIds.navWalletTab);

    // The Wallets first; the classes wait below with their totals.
    const wallet = '${SemanticsIds.walletCardItem}.a1';
    expect(byId(wallet), findsOneWidget);
    expect(textIn(_stock, 'Rp 4.000.000'), findsOneWidget);
    // Of Wallets and assets together; a debt has no share.
    expect(textIn(_stock, '2 aset'), findsOneWidget);
    const debt = '${SemanticsIds.walletClassItem}.debt';
    expect(textIn(debt, '-Rp 2.000.000'), findsOneWidget);
    expect(byId('${SemanticsIds.walletClassItem}.gold'), findsNothing);
    expect(byId('$_item.BBCA'), findsNothing);

    await tapId(tester, _stock);
    expect(byId(wallet), findsNothing);
    expect(textIn('$_item.BBCA', 'Rp 3.000.000'), findsOneWidget);
    // The dearest first, until sorted by name the other way round.
    double y(String id) => tester.getTopLeft(byId('$_item.$id')).dy;
    expect(y('BBCA'), lessThan(y('TLKM')));

    await tapId(tester, _stock);
    expect(byId('$_item.BBCA'), findsNothing);

    await tapId(tester, _stock);
    // Its own details, not those of every asset.
    await tapId(tester, '${SemanticsIds.walletClassOpenButton}.stock');
    expect(
      find.descendant(
        of: byId('${SemanticsIds.classSliceItem}.0'),
        matching: find.text('75,0%'),
      ),
      findsOneWidget,
    );
    await tapId(tester, '${SemanticsIds.classRowItem}.BBCA');
    expect(byId(SemanticsIds.assetValueText), findsOneWidget);
    await tapId(tester, SemanticsIds.assetBackButton);
    await tapId(tester, SemanticsIds.classBackButton);
    expect(byId(_stock), findsOneWidget);
  });

  testWidgets('more than six cards wait behind a button', (tester) async {
    await signedIn(tester, wealth: _wealth(stocks: 9));
    await tapId(tester, SemanticsIds.navWalletTab);
    await tapId(tester, _stock);
    Finder cards() => find.bySemanticsIdentifier(RegExp('^$_item\\.'));
    expect(cards(), findsNWidgets(6));
    await tapId(tester, '$_stock.more');
    expect(cards(), findsNWidgets(9));
  });

  testWidgets('Wallets are filtered by kind and sorted', (tester) async {
    await signedIn(
      tester,
      view: MoneyView(
        currency: 'IDR',
        budgets: const [],
        freeFundsMinor: 600,
        wallets: [
          for (final (id, code, name, balance) in [
            ('w1', 'jago', 'Jago', 200),
            ('w2', 'gopay', 'GoPay', 100),
            ('w3', 'bca', 'BCA', 300),
          ])
            WalletView(
              id: id,
              institutionCode: code,
              institutionName: name,
              name: 'Utama',
              currency: 'IDR',
              budgeted: true,
              balanceMinor: balance,
              freeFundsMinor: balance,
            ),
        ],
      ),
    );
    await tapId(tester, SemanticsIds.navWalletTab);
    List<String> shown() => [
      for (final (id, _) in [
        for (final id in ['w1', 'w2', 'w3'])
          if (byId('${SemanticsIds.walletCardItem}.$id').evaluate().isNotEmpty)
            (
              id,
              tester.getTopLeft(byId('${SemanticsIds.walletCardItem}.$id')).dy,
            ),
      ]..sort((a, b) => a.$2.compareTo(b.$2)))
        id,
    ];
    expect(shown(), ['w3', 'w2', 'w1']);

    await tapId(tester, SemanticsIds.walletSortButton);
    await tapId(tester, '${SemanticsIds.walletSortItem}.value');
    expect(shown(), ['w3', 'w1', 'w2']);
    await tapId(tester, SemanticsIds.walletSortButton);
    await tapId(tester, '${SemanticsIds.walletSortItem}.name');
    expect(shown(), ['w3', 'w2', 'w1']);

    // The title drops down what shows.
    await tapId(tester, SemanticsIds.walletKindsButton);
    await tapId(tester, '${SemanticsIds.walletKindsButton}.custom');
    await tapId(tester, '${SemanticsIds.walletKindsButton}.bank');
    expect(shown(), ['w2']);
    // The last kind that shows cannot go too.
    await tapId(tester, '${SemanticsIds.walletKindsButton}.ewallet');
    expect(shown(), ['w2']);
    await tapId(tester, '${SemanticsIds.walletKindsButton}.close');
    await tapId(tester, SemanticsIds.walletKindsButton);
    // No investment held: nothing to tell cash from.
    expect(byId('${SemanticsIds.walletKindsButton}.cash'), findsNothing);
    await tapId(tester, '${SemanticsIds.walletKindsButton}.all');
    expect(shown(), hasLength(3));
  });
}
