import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/wealth/presentation/wealth_controller.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

final _clock = wealthClockProvider.overrideWithValue(
  () => DateTime(2026, 12, 17),
);

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

/// Signed in on the Wealth tab; [sample] is a demo user on the sample data.
Future<ProviderContainer> _wealth(
  WidgetTester tester, {
  bool sample = true,
}) async {
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    overrides: [_clock],
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  if (sample) container.read(sampleDataProvider.notifier).use();
  await _tap(tester, SemanticsIds.navWealthTab);
  return container;
}

String _item(String id) => '${SemanticsIds.wealthAssetItem}.$id';

void main() {
  testWidgets('the Wealth tab shows net worth, Wallets and investments', (
    tester,
  ) async {
    await _wealth(tester);

    expect(textIn(SemanticsIds.wealthNetText, 'Rp 21.840.000'), findsOneWidget);
    expect(find.text('Kekayaan bersih'), findsOneWidget);
    expect(textIn(SemanticsIds.wealthWalletsText, 'Rp 5.600.000'), findsOne);
    expect(
      textIn(SemanticsIds.wealthInvestmentsText, 'Rp 16.240.000'),
      findsOneWidget,
    );
    expect(textIn(SemanticsIds.wealthDebtsText, 'Rp 0'), findsOneWidget);
    expect(find.text('Kurs 7 Des'), findsOneWidget);
    expect(textIn(SemanticsIds.wealthRateText, 'Rp 16.250'), findsOneWidget);
    // Wallet cards, then the biggest holdings first.
    expect(find.text('Utama'), findsOneWidget);
    expect(byId('${SemanticsIds.wealthWalletItem}.s1'), findsOneWidget);
    expect(textIn(_item('gold'), 'Emas'), findsOneWidget);
    expect(textIn(_item('gold'), '5 gram, harga 1 Des'), findsOneWidget);
    expect(textIn(_item('gold'), 'Rp 7.250.000'), findsOneWidget);
    expect(
      tester.getTopLeft(byId(_item('gold'))).dy,
      lessThan(tester.getTopLeft(byId(_item('stock'))).dy),
    );
  });

  testWidgets('the USD chip shows the same wealth in dollars', (tester) async {
    await _wealth(tester);
    await _tap(tester, '${SemanticsIds.wealthCurrencyItem}.usd');

    // 21.840.000 / 16.250 = 1.344.
    expect(textIn(SemanticsIds.wealthNetText, r'US$1.344,00'), findsOneWidget);
    expect(textIn(SemanticsIds.wealthRateText, 'Rp 16.250'), findsOneWidget);
    await _tap(tester, '${SemanticsIds.wealthCurrencyItem}.idr');
    expect(textIn(SemanticsIds.wealthNetText, 'Rp 21.840.000'), findsOne);
  });

  testWidgets('a user without data starts at zero with nothing to convert', (
    tester,
  ) async {
    await _wealth(tester, sample: false);

    expect(textIn(SemanticsIds.wealthNetText, 'Rp 0'), findsOneWidget);
    expect(find.text('Belum ada wallet.'), findsOneWidget);
    expect(find.text('Belum ada investasi.'), findsOneWidget);
    expect(byId(SemanticsIds.wealthRateText), findsNothing);
    expect(byId(SemanticsIds.wealthAllButton), findsNothing);

    // Without a rate the dollar chip does nothing.
    await tester.tap(byId('${SemanticsIds.wealthCurrencyItem}.usd'));
    await tester.pumpAndSettle();
    expect(textIn(SemanticsIds.wealthNetText, 'Rp 0'), findsOneWidget);

    await _tap(tester, SemanticsIds.wealthEmptyAddButton);
    expect(find.text('Aset baru'), findsOneWidget);
  });

  testWidgets('All opens the list and Add opens the form', (tester) async {
    await _wealth(tester);
    await _tap(tester, SemanticsIds.wealthAllButton);

    expect(find.text('Nilai sekarang'), findsOneWidget);
    expect(
      textIn(SemanticsIds.wealthAssetsValueText, 'Rp 16.240.000'),
      findsOneWidget,
    );
    expect(find.text('Untung belum direalisasi'), findsOneWidget);
    expect(
      textIn(SemanticsIds.wealthAssetsGainText, '+Rp 485.000'),
      findsOneWidget,
    );
    for (final group in ['Saham', 'Emas', 'Deposito']) {
      expect(find.text(group), findsWidgets, reason: group);
    }
    final stock = '${SemanticsIds.wealthAssetsRowItem}.stock';
    expect(textIn(stock, 'BBCA'), findsOneWidget);
    expect(textIn(stock, '2 lot, harga 7 Des'), findsOneWidget);
    expect(textIn(stock, 'Rp 1.940.000'), findsOneWidget);
    expect(textIn(stock, '+3,2%'), findsOneWidget);
    final gold = '${SemanticsIds.wealthAssetsRowItem}.gold';
    expect(textIn(gold, '+6,2%'), findsOneWidget);
    final deposit = '${SemanticsIds.wealthAssetsRowItem}.deposit';
    expect(textIn(deposit, 'Cair 12 Mar 2027'), findsOneWidget);
    expect(textIn(deposit, '4,0% setahun'), findsOneWidget);
    expect(
      find.text('Harga diisi sendiri. Hanya kurs USD/IDR yang otomatis.'),
      findsOneWidget,
    );

    await _tap(tester, SemanticsIds.wealthAssetsAddButton);
    expect(find.text('Aset baru'), findsOneWidget);
    await _tap(tester, SemanticsIds.wealthFormBackButton);
    await _tap(tester, SemanticsIds.wealthAssetsBackButton);
    expect(byId(SemanticsIds.wealthNetText), findsOneWidget);
  });

  testWidgets('the form previews the value and saves a stock', (tester) async {
    final container = await _wealth(tester, sample: false);
    container.read(routerProvider).go('/wealth/assets/new');
    await tester.pumpAndSettle();

    await enter(tester, SemanticsIds.wealthFormNameInput, 'Bank Central Asia');
    await enter(tester, SemanticsIds.wealthFormSymbolInput, 'bbca');
    await enter(tester, SemanticsIds.wealthFormQuantityInput, '2');
    await enter(tester, SemanticsIds.wealthFormBuyPriceInput, '9400');
    await enter(tester, SemanticsIds.wealthFormNowPriceInput, '9700');
    await tester.pumpAndSettle();

    expect(find.text('1 lot = 100 lembar.'), findsOneWidget);
    expect(
      textIn(SemanticsIds.wealthFormValueText, 'Rp 1.940.000'),
      findsOneWidget,
    );
    expect(
      textIn(SemanticsIds.wealthFormCostText, 'Rp 1.880.000'),
      findsOneWidget,
    );

    await _tap(tester, SemanticsIds.wealthFormSaveButton);

    // Back on the list, with the new asset in its class.
    expect(
      textIn(SemanticsIds.wealthAssetsValueText, 'Rp 1.940.000'),
      findsOneWidget,
    );
    expect(find.text('BBCA'), findsOneWidget);
    expect(find.text('2 lot, harga 17 Des'), findsOneWidget);
    expect(find.text('+3,2%'), findsOneWidget);
    final held = container.read(assetsProvider).single;
    expect(held.quantityMilli, 200000);
    expect(held.symbol, 'BBCA');
  });

  testWidgets('an empty or oversized form saves nothing', (tester) async {
    final container = await _wealth(tester, sample: false);
    container.read(routerProvider).go('/wealth/assets/new');
    await tester.pumpAndSettle();

    await _tap(tester, SemanticsIds.wealthFormSaveButton);
    expect(find.text('Wajib diisi.'), findsOneWidget);
    expect(find.text('Isi jumlah yang valid, lebih dari 0.'), findsWidgets);
    expect(container.read(assetsProvider), isEmpty);

    await enter(tester, SemanticsIds.wealthFormNameInput, 'X');
    await enter(tester, SemanticsIds.wealthFormQuantityInput, '5');
    await enter(tester, SemanticsIds.wealthFormBuyPriceInput, '1');
    // 5 lot x 100 shares at Rp999.999.999.999 is past the app limit.
    await enter(tester, SemanticsIds.wealthFormNowPriceInput, '999999999999');
    await _tap(tester, SemanticsIds.wealthFormSaveButton);
    expect(container.read(assetsProvider), isEmpty);
    expect(find.text('Isi jumlah yang valid, lebih dari 0.'), findsOneWidget);
  });

  testWidgets('a deposit asks for a principal and its value only', (
    tester,
  ) async {
    final container = await _wealth(tester, sample: false);
    container.read(routerProvider).go('/wealth/assets/new');
    await tester.pumpAndSettle();

    await _tap(tester, '${SemanticsIds.wealthFormClassItem}.deposit');
    expect(byId(SemanticsIds.wealthFormSymbolInput), findsNothing);
    expect(byId(SemanticsIds.wealthFormQuantityInput), findsNothing);
    await enter(tester, SemanticsIds.wealthFormNameInput, 'Deposito Jago');
    await enter(tester, SemanticsIds.wealthFormBuyPriceInput, '7000000');
    await enter(tester, SemanticsIds.wealthFormNowPriceInput, '7050000');
    await _tap(tester, SemanticsIds.wealthFormSaveButton);

    final held = container.read(assetsProvider).single;
    expect(held.klass.name, 'deposit');
    expect(held.valueMinor, 7050000);
    expect(
      textIn(SemanticsIds.wealthAssetsValueText, 'Rp 7.050.000'),
      findsOne,
    );
  });

  testWidgets('English labels and dark mode build', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(locale: 'en'),
      locale: const Locale('en'),
      overrides: [_clock],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    container.read(sampleDataProvider.notifier).use();
    await _tap(tester, SemanticsIds.navWealthTab);

    expect(find.text('Net worth'), findsOneWidget);
    expect(find.text('Rate Dec 7'), findsOneWidget);
    expect(find.text('5 g, price Dec 1'), findsOneWidget);
    await _tap(tester, SemanticsIds.wealthAllButton);
    expect(find.text('+3.2%'), findsOneWidget);
    expect(find.text('4.0% a year'), findsOneWidget);
  });

  testWidgets('large text on a small phone does not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _wealth(tester);
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -3000),
    );
    await tester.pumpAndSettle();
    await _tap(tester, SemanticsIds.wealthAllButton);
    await _tap(tester, SemanticsIds.wealthAssetsAddButton);
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -3000),
    );
    await tester.pumpAndSettle();
  });
}
