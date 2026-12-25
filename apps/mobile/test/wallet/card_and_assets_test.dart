import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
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
    await tapId(tester, SemanticsIds.walletDesignButton);
    await tapId(tester, '${SemanticsIds.cardEditColorItem}.0F766E');
    await tapId(tester, SemanticsIds.cardEditSaveButton);

    expect(money.calls.single.args['color'], '#0F766E');
  });

  testWidgets('each asset class is one card, a debt as a minus', (
    tester,
  ) async {
    await signedIn(
      tester,
      wealth: FakeWealthRepository(
        assets: [
          _asset('BBCA', AssetClass.stock, 3000000),
          _asset('TLKM', AssetClass.stock, 1000000),
          _asset('KPR', AssetClass.debt, 2000000),
        ],
        summaries: {
          'IDR': const WealthSummary(
            currency: 'IDR',
            accountsMinor: 6000000,
            investmentsMinor: 4000000,
            debtsMinor: 2000000,
            netMinor: 8000000,
            valueById: {'BBCA': 3000000, 'TLKM': 1000000, 'KPR': 2000000},
          ),
        },
      ),
    );
    await tapId(tester, SemanticsIds.navWalletTab);

    const stock = '${SemanticsIds.walletClassItem}.stock';
    expect(textIn(stock, 'BBCA, TLKM'), findsOneWidget);
    expect(textIn(stock, 'Rp 4.000.000'), findsOneWidget);
    // Of Wallets and assets together; a debt has no share.
    expect(textIn(stock, '40,0%'), findsOneWidget);
    const debt = '${SemanticsIds.walletClassItem}.debt';
    expect(textIn(debt, '-Rp 2.000.000'), findsOneWidget);
    expect(byId('${SemanticsIds.walletClassItem}.gold'), findsNothing);

    await tapId(tester, stock);
    expect(byId('${SemanticsIds.walletClassItem}.stock'), findsNothing);
  });
}
