import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/wealth/domain/asset.dart';
import 'package:simpul/features/wealth/presentation/wealth_controller.dart';

import '../record/record_robot.dart' show isSelected;
import '../support/fake_market.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_wealth_repository.dart';
import '../support/pump_app.dart';
import '../support/sample_wealth_repository.dart';
import '../support/wealth_fixtures.dart';

final _clock = wealthClockProvider.overrideWithValue(
  () => DateTime(2026, 12, 17),
);

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

/// Signed in on the assets page. [sample] fills it with the mockup data (an
/// in-memory repository over the sample Wallets); otherwise [repo] answers
/// as the server.
Future<ProviderContainer> _wealth(
  WidgetTester tester, {
  bool sample = false,
  FakeWealthRepository? repo,
  String locale = 'id',
  String? at,
  FakeMarket? market,
}) async {
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(locale: locale),
    locale: Locale(locale),
    overrides: [
      _clock,
      if (sample) moneyViewProvider.overrideWithValue(sampleMoneyView),
    ],
    wealth: sample
        ? SampleWealthRepository(
            seed: sampleAssets,
            rate: FxRate(idrPerUsd: 16250, asOf: DateTime(2026, 12, 7)),
            now: () => DateTime(2026, 12, 17),
            wallets: () => (
              currency: sampleMoneyView.currency,
              totalMinor: sampleMoneyView.totalMinor,
            ),
          )
        : repo,
    market: market,
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  if (at == null) {
    await _tap(tester, SemanticsIds.navWalletTab);
    await openPath(tester, '/wallet/assets');
  } else {
    container.read(routerProvider).go(at);
    await tester.pumpAndSettle();
  }
  return container;
}

String _row(String id) => '${SemanticsIds.wealthAssetsRowItem}.$id';

WealthSummary _summary({
  String currency = 'IDR',
  int accounts = 5600000,
  int investments = 1940000,
  int debts = 0,
  int net = 7540000,
  int? pnl = 60000,
  Map<String, int> values = const {'a1': 1940000},
  FxStamp? fx,
}) => WealthSummary(
  currency: currency,
  accountsMinor: accounts,
  investmentsMinor: investments,
  debtsMinor: debts,
  netMinor: net,
  pnlMinor: pnl,
  pnlPct: '3.2',
  valueById: values,
  fx: fx,
);

FakeWealthRepository _server({
  List<Asset>? assets,
  Map<String, WealthSummary>? summaries,
}) => FakeWealthRepository(
  assets: assets ?? [assetFixture('a1')],
  summaries: summaries ?? {'IDR': _summary()},
);

Finder _text(String text) => find.text(text);

void main() {
  group('on the sample data', () {
    testWidgets('the tab shows net worth, Wallets and investments', (
      tester,
    ) async {
      await _wealth(tester, sample: true);

      expect(
        textIn(SemanticsIds.wealthNetText, 'Rp 25.902.500'),
        findsOneWidget,
      );
      expect(_text('Kekayaan bersih'), findsOneWidget);
      expect(textIn(SemanticsIds.wealthWalletsText, 'Rp 9.662.500'), findsOne);
      expect(
        textIn(SemanticsIds.wealthInvestmentsText, 'Rp 16.240.000'),
        findsOneWidget,
      );
      expect(textIn(SemanticsIds.wealthDebtsText, 'Rp 0'), findsOneWidget);
      expect(_text('Kurs 7 Des'), findsOneWidget);
      expect(textIn(SemanticsIds.wealthRateText, 'Rp 16.250'), findsOne);
      expect(byId(SemanticsIds.wealthRateStaleText), findsNothing);
      expect(textIn(_row('gold'), 'Emas'), findsOneWidget);
      expect(textIn(_row('gold'), '5 gram, harga 1 Des'), findsOneWidget);
      expect(textIn(_row('gold'), 'Rp 7.250.000'), findsOneWidget);
    });

    testWidgets('the USD chip shows the same wealth in dollars', (
      tester,
    ) async {
      await _wealth(tester, sample: true);
      await _tap(tester, '${SemanticsIds.wealthCurrencyItem}.usd');

      // 25.902.500 / 16.250 = 1.594, each part rounded on its own.
      expect(
        textIn(SemanticsIds.wealthNetText, r'US$1.594,00'),
        findsOneWidget,
      );
      expect(textIn(SemanticsIds.wealthRateText, 'Rp 16.250'), findsOne);
      await _tap(tester, '${SemanticsIds.wealthCurrencyItem}.idr');
      expect(textIn(SemanticsIds.wealthNetText, 'Rp 25.902.500'), findsOne);
    });

    testWidgets('All opens the list, a row its details, then the form', (
      tester,
    ) async {
      await _wealth(tester, sample: true);

      expect(
        textIn(SemanticsIds.wealthInvestmentsText, 'Rp 16.240.000'),
        findsOneWidget,
      );
      expect(_text('Untung belum direalisasi'), findsOneWidget);
      expect(
        textIn(SemanticsIds.wealthAssetsGainText, '+Rp 485.000'),
        findsOneWidget,
      );
      for (final group in ['Saham', 'Emas', 'Deposito']) {
        expect(_text(group), findsWidgets, reason: group);
      }
      expect(textIn(_row('stock'), 'BBCA'), findsOneWidget);
      expect(textIn(_row('stock'), '2 lot, harga 7 Des'), findsOneWidget);
      expect(textIn(_row('stock'), 'Rp 1.940.000'), findsOneWidget);
      expect(textIn(_row('stock'), '+3,2%'), findsOneWidget);
      expect(textIn(_row('gold'), '+6,2%'), findsOneWidget);
      expect(textIn(_row('deposit'), 'Cair 12 Mar 2027'), findsOneWidget);
      expect(textIn(_row('deposit'), '4,0% setahun'), findsOneWidget);
      expect(
        _text('Harga diisi sendiri. Hanya kurs USD/IDR yang otomatis.'),
        findsOneWidget,
      );

      await _tap(tester, _row('stock'));
      expect(byId(SemanticsIds.assetValueText), findsOneWidget);
      expect(find.text('Bank Central Asia'), findsOneWidget);
      await _tap(tester, SemanticsIds.assetEditButton);
      expect(byId(SemanticsIds.wealthFormSaveButton), findsOneWidget);
      await _tap(tester, SemanticsIds.wealthFormBackButton);
      await _tap(tester, SemanticsIds.assetBackButton);
      await _tap(tester, SemanticsIds.wealthAssetsAddButton);
      expect(_text('Aset baru'), findsOneWidget);
      await _tap(tester, SemanticsIds.wealthFormBackButton);
      await _tap(tester, SemanticsIds.wealthAssetsBackButton);
      expect(byId(SemanticsIds.walletTotalText), findsOneWidget);
    });

    testWidgets('a sample asset can be edited and archived', (tester) async {
      await _wealth(tester, sample: true, at: '/wallet/assets/gold/edit');

      await enter(tester, SemanticsIds.wealthFormNowPriceInput, '1500000');
      await _tap(tester, SemanticsIds.wealthFormSaveButton);
      expect(
        textIn(SemanticsIds.wealthInvestmentsText, 'Rp 16.490.000'),
        findsOneWidget,
      );
      expect(textIn(_row('gold'), 'Rp 7.500.000'), findsOneWidget);

      await _tap(tester, _row('gold'));
      await _tap(tester, SemanticsIds.assetEditButton);
      await _tap(tester, SemanticsIds.wealthFormArchiveButton);
      await _tap(tester, SemanticsIds.wealthFormArchiveConfirmButton);
      // The form and the detail under it are both gone.
      expect(byId(SemanticsIds.assetValueText), findsNothing);
      await openPath(tester, '/wallet/assets');
      expect(byId(_row('gold')), findsNothing);
      expect(
        textIn(SemanticsIds.wealthInvestmentsText, 'Rp 8.990.000'),
        findsOneWidget,
      );
    });
  });

  group('from the server', () {
    testWidgets('the overview shows the server figures and the rate stamp', (
      tester,
    ) async {
      final repo = _server(
        summaries: {
          'IDR': _summary(
            debts: 500000,
            net: 7040000,
            fx: FxStamp(
              rate: '16789.1234',
              rateDate: DateTime(2026, 12, 15),
              stale: false,
            ),
          ),
        },
      );
      await _wealth(tester, repo: repo);

      expect(textIn(SemanticsIds.wealthNetText, 'Rp 7.040.000'), findsOne);
      expect(textIn(SemanticsIds.wealthWalletsText, 'Rp 5.600.000'), findsOne);
      expect(textIn(SemanticsIds.wealthDebtsText, 'Rp 500.000'), findsOne);
      expect(_text('Kurs 15 Des'), findsOneWidget);
      expect(textIn(SemanticsIds.wealthRateText, 'Rp 16.789,12'), findsOne);
      expect(byId(SemanticsIds.wealthRateStaleText), findsNothing);
      expect(textIn(_row('a1'), 'BBCA'), findsOneWidget);
      expect(textIn(_row('a1'), '2 lot, harga 7 Des'), findsOneWidget);
      expect(repo.summariesAsked, ['IDR']);
    });

    testWidgets('a stale rate is said in words, not by colour alone', (
      tester,
    ) async {
      final repo = _server(
        summaries: {
          'IDR': _summary(
            fx: FxStamp(
              rate: '16250',
              rateDate: DateTime(2026, 12, 1),
              stale: true,
            ),
          ),
        },
      );
      await _wealth(tester, repo: repo);

      expect(
        textIn(
          SemanticsIds.wealthRateStaleText,
          'Kurs ini dari 1 Des, sudah lebih dari 4 hari. '
          'Angka hasil konversi bisa meleset.',
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });

    testWidgets('no rate line when nothing needed a rate', (tester) async {
      await _wealth(tester, repo: _server());

      expect(byId(SemanticsIds.wealthNetText), findsOneWidget);
      expect(byId(SemanticsIds.wealthRateText), findsNothing);
    });

    testWidgets('the USD chip asks the server for dollars', (tester) async {
      final repo = _server(
        summaries: {
          'IDR': _summary(),
          'USD': _summary(
            currency: 'USD',
            net: 46400,
            accounts: 34462,
            investments: 11938,
            values: {'a1': 11938},
            fx: FxStamp(
              rate: '16250',
              rateDate: DateTime(2026, 12, 15),
              stale: false,
            ),
          ),
        },
      );
      await _wealth(tester, repo: repo);
      await _tap(tester, '${SemanticsIds.wealthCurrencyItem}.usd');

      expect(repo.summariesAsked, ['IDR', 'USD']);
      expect(textIn(SemanticsIds.wealthNetText, r'US$464,00'), findsOne);
      // The row shows its value in the display currency.
      expect(textIn(_row('a1'), r'US$119,38'), findsOneWidget);
    });

    testWidgets('FX_UNAVAILABLE says why and offers the way back', (
      tester,
    ) async {
      final repo = _server();
      await _wealth(tester, repo: repo);
      repo.summaryErrors['USD'] = problemError(503, 'FX_UNAVAILABLE');
      await _tap(tester, '${SemanticsIds.wealthCurrencyItem}.usd');

      expect(
        textIn(
          SemanticsIds.wealthErrorText,
          'Kurs USD/IDR belum tersimpan, jadi angka belum bisa dikonversi. '
          'Coba lagi nanti, atau tampilkan mata uang dasarmu.',
        ),
        findsOneWidget,
      );
      expect(byId(SemanticsIds.wealthNetText), findsNothing);
      // The Wallets and the list stay usable under the message.
      expect(byId(_row('a1')), findsOneWidget);

      await _tap(tester, SemanticsIds.wealthBaseButton);
      expect(byId(SemanticsIds.wealthErrorText), findsNothing);
      expect(textIn(SemanticsIds.wealthNetText, 'Rp 7.540.000'), findsOne);
    });

    testWidgets('a failed summary retries and recovers', (tester) async {
      final repo = _server()..summaryError = problemError(500, 'INTERNAL');
      await _wealth(tester, repo: repo, at: '/wallet/assets');

      expect(
        textIn(
          SemanticsIds.wealthErrorText,
          'Kekayaan bersih tidak bisa dimuat. Periksa koneksimu, lalu coba lagi.',
        ),
        findsOneWidget,
      );
      // Base currency already shown, so there is no "show in" button.
      expect(byId(SemanticsIds.wealthBaseButton), findsNothing);

      repo.summaryError = null;
      await _tap(tester, SemanticsIds.wealthRetryButton);
      expect(textIn(SemanticsIds.wealthNetText, 'Rp 7.540.000'), findsOne);
    });

    testWidgets('a failed list retries and recovers', (tester) async {
      final repo = _server()..listError = problemError(500, 'INTERNAL');
      await _wealth(tester, repo: repo);

      expect(byId(SemanticsIds.wealthAssetsErrorText), findsOneWidget);

      repo.listError = null;
      await _tap(tester, SemanticsIds.wealthAssetsRetryButton);
      expect(byId(_row('a1')), findsOneWidget);
    });

    testWidgets('a spinner shows while the figures load', (tester) async {
      final repo = _server()..gate = Completer<void>();
      // Home holds its own spinner behind the gate, so no pumpAndSettle.
      await tester.pumpWidget(
        appUnderTest(
          FakeAuthRepository()..restored = fakeSession(),
          overrides: [_clock],
          wealth: repo,
        ),
      );
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      ).read(routerProvider).go('/wallet/assets');
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.bySemanticsLabel('Memuat kekayaan'), findsWidgets);
      expect(byId(SemanticsIds.wealthNetText), findsNothing);

      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(byId(SemanticsIds.wealthNetText), findsOneWidget);
    });

    testWidgets('a user without assets starts at zero with an Add button', (
      tester,
    ) async {
      final repo = _server(
        assets: const [],
        summaries: {
          'IDR': _summary(
            accounts: 0,
            investments: 0,
            net: 0,
            pnl: null,
            values: const {},
          ),
        },
      );
      await _wealth(tester, repo: repo, at: '/wallet/assets');

      expect(textIn(SemanticsIds.wealthNetText, 'Rp 0'), findsOneWidget);
      expect(_text('Belum ada investasi.'), findsOneWidget);
      expect(byId(SemanticsIds.wealthRateText), findsNothing);

      await _tap(tester, SemanticsIds.wealthEmptyAddButton);
      expect(_text('Aset baru'), findsOneWidget);
    });

    testWidgets('the list groups by class and counts a debt apart', (
      tester,
    ) async {
      final repo = _server(
        assets: [
          assetFixture('a1'),
          assetFixture(
            'd1',
            klass: AssetClass.debt,
            name: 'Cicilan motor',
            symbol: null,
            quantity: '1',
            avg: '2000000',
            price: '1500000',
            value: 1500000,
            cost: 2000000,
            pnl: null,
            pnlPct: null,
            maturity: DateTime(2027, 6, 1),
            rate: '9.5',
          ),
        ],
        summaries: {
          'IDR': _summary(
            investments: 1940000,
            debts: 1500000,
            values: {'a1': 1940000, 'd1': 1500000},
          ),
        },
      );
      await _wealth(tester, repo: repo, at: '/wallet/assets');

      expect(
        textIn(SemanticsIds.wealthInvestmentsText, 'Rp 1.940.000'),
        findsOneWidget,
      );
      expect(textIn(_row('a1'), '+3,2%'), findsOneWidget);
      expect(_text('Utang'), findsWidgets);
      expect(textIn(_row('d1'), 'Cicilan motor'), findsOneWidget);
      expect(textIn(_row('d1'), 'Rp 1.500.000'), findsOneWidget);
      expect(textIn(_row('d1'), 'Cair 1 Jun 2027'), findsOneWidget);
      expect(textIn(_row('d1'), '9,5% setahun'), findsOneWidget);
    });

    testWidgets('the list stays usable in its own currency without a rate', (
      tester,
    ) async {
      final repo = _server()
        ..summaryError = problemError(503, 'FX_UNAVAILABLE');
      await _wealth(tester, repo: repo, at: '/wallet/assets');

      expect(byId(SemanticsIds.wealthRetryButton), findsOneWidget);
      expect(textIn(_row('a1'), 'Rp 1.940.000'), findsOneWidget);
    });
  });

  group('the form', () {
    Future<ProviderContainer> form(
      WidgetTester tester,
      FakeWealthRepository repo, [
      String at = '/wallet/assets/new',
    ]) => _wealth(tester, repo: repo, at: at);

    bool saveEnabled(WidgetTester tester) =>
        tester
            .widget<IconButton>(
              find.descendant(
                of: byId(SemanticsIds.wealthFormSaveButton),
                matching: find.byType(IconButton),
              ),
            )
            .onPressed !=
        null;

    testWidgets('Save waits for a name, a quantity and a price', (
      tester,
    ) async {
      await form(tester, _server(assets: const []));
      expect(saveEnabled(tester), isFalse);

      await enter(
        tester,
        SemanticsIds.wealthFormNameInput,
        'Bank Central Asia',
      );
      await enter(tester, SemanticsIds.wealthFormQuantityInput, '2');
      await tester.pumpAndSettle();
      expect(saveEnabled(tester), isFalse);

      await enter(tester, SemanticsIds.wealthFormNowPriceInput, '9700');
      await tester.pumpAndSettle();
      // The buy price is optional (no cost, no PnL).
      expect(saveEnabled(tester), isTrue);
    });

    testWidgets('a bad number says so beside its field', (tester) async {
      await form(tester, _server(assets: const []));

      await enter(tester, SemanticsIds.wealthFormNameInput, 'X');
      await enter(tester, SemanticsIds.wealthFormQuantityInput, 'abc');
      // 5 lot x 100 shares at Rp999.999.999.999 is past the ledger ceiling.
      await enter(tester, SemanticsIds.wealthFormQuantityInput, '5');
      await enter(tester, SemanticsIds.wealthFormNowPriceInput, '999999999999');
      await tester.pumpAndSettle();

      expect(_text('Isi jumlah yang valid, lebih dari 0.'), findsOneWidget);
      expect(saveEnabled(tester), isFalse);

      await enter(tester, SemanticsIds.wealthFormNameInput, '');
      await tester.pumpAndSettle();
      expect(_text('Wajib diisi.'), findsOneWidget);
    });

    testWidgets('a stock is typed in lots and sent in shares', (tester) async {
      final repo = _server(assets: const []);
      await form(tester, repo);

      await enter(
        tester,
        SemanticsIds.wealthFormNameInput,
        'Bank Central Asia',
      );
      await tester.pumpAndSettle();
      // Its name says which one it is.
      expect(byId(SemanticsIds.wealthFormSymbolInput), findsNothing);
      await enter(tester, SemanticsIds.wealthFormQuantityInput, '2');
      await enter(tester, SemanticsIds.wealthFormBuyPriceInput, '9.400');
      await enter(tester, SemanticsIds.wealthFormNowPriceInput, '9700');
      await tester.pumpAndSettle();

      expect(_text('1 lot = 100 lembar.'), findsOneWidget);
      expect(
        textIn(SemanticsIds.wealthFormValueText, 'Rp 1.940.000'),
        findsOneWidget,
      );
      expect(
        textIn(SemanticsIds.wealthFormCostText, 'Rp 1.880.000'),
        findsOneWidget,
      );

      await _tap(tester, SemanticsIds.wealthFormSaveButton);

      final sent = repo.created!;
      expect(sent.klass, AssetClass.stock);
      expect(sent.name, 'Bank Central Asia');
      expect(sent.symbol, 'BBCA');
      expect(sent.quantity, '200');
      expect(sent.avgBuyPrice, '9400');
      expect(sent.currentPrice, '9700');
      expect(sent.currency, 'IDR');
      // Back on the list, with the new asset in its class.
      expect(byId(SemanticsIds.wealthInvestmentsText), findsOneWidget);
      expect(textIn(_row('new-0'), 'BBCA'), findsOneWidget);
    });

    testWidgets('a dollar asset takes cents and the USD chip', (tester) async {
      final repo = _server(assets: const []);
      await form(tester, repo);

      await _tap(tester, '${SemanticsIds.wealthFormCurrencyItem}.usd');
      await enter(tester, SemanticsIds.wealthFormNameInput, 'Apple');
      await enter(tester, SemanticsIds.wealthFormQuantityInput, '2');
      await enter(tester, SemanticsIds.wealthFormNowPriceInput, '190,25');
      await tester.pumpAndSettle();

      // 2 shares x 190.25: only the IDX trades in lots.
      expect(
        textIn(SemanticsIds.wealthFormValueText, r'US$380,50'),
        findsOneWidget,
      );
      await _tap(tester, SemanticsIds.wealthFormSaveButton);
      expect(repo.created!.currency, 'USD');
      expect(repo.created!.currentPrice, '190.25');
      expect(repo.created!.avgBuyPrice, isNull);
    });

    testWidgets('a coin is recognised and follows the market', (tester) async {
      final repo = _server(assets: const []);
      await _wealth(
        tester,
        repo: repo,
        at: '/wallet/assets/new',
        market: FakeMarket({
          'BTC': (
            usd: '48000.5',
            idr: '887000000',
            source: 'CoinGecko',
            fetchedAt: DateTime(2026, 12, 30),
          ),
        }),
      );
      const follow = SemanticsIds.wealthFormFollowToggle;
      await enter(tester, SemanticsIds.wealthFormNameInput, 'btc');
      await tester.pumpAndSettle();
      expect(
        isSelected(tester, '${SemanticsIds.wealthFormClassItem}.crypto'),
        isTrue,
      );
      expect(textIn(follow, 'Rp 887.000.000 · CoinGecko'), findsOneWidget);
      expect(byId(SemanticsIds.wealthFormNowPriceInput), findsNothing);
      await enter(tester, SemanticsIds.wealthFormNameInput, 'bitc');
      await tester.pumpAndSettle();
      await _tap(tester, '${SemanticsIds.wealthFormSuggestItem}.BTC');
      await enter(tester, SemanticsIds.wealthFormQuantityInput, '0,5');
      await enter(tester, SemanticsIds.wealthFormBuyPriceInput, '443500000');
      await tester.pumpAndSettle();
      expect(
        textIn(SemanticsIds.wealthFormValueText, 'Rp 443.500.000'),
        findsOneWidget,
      );
      expect(
        textIn(SemanticsIds.wealthFormGainText, '+Rp 221.750.000 · +100,0%'),
        findsOneWidget,
      );
      await _tap(tester, SemanticsIds.wealthFormSaveButton);
      final sent = repo.created!;
      expect(
        (sent.klass, sent.name, sent.symbol),
        (AssetClass.crypto, 'Bitcoin', 'BTC'),
      );
      expect((sent.quantity, sent.currentPrice), ('0.5', '887000000'));
      expect(sent.followsMarket, isTrue);
    });

    testWidgets('without a price now, one is typed', (tester) async {
      final repo = _server(assets: const []);
      await form(tester, repo);
      await enter(tester, SemanticsIds.wealthFormNameInput, 'Solana');
      await enter(tester, SemanticsIds.wealthFormQuantityInput, '2');
      await tester.pumpAndSettle();
      expect(find.textContaining('Isi sendiri dulu'), findsOneWidget);
      await enter(tester, SemanticsIds.wealthFormNowPriceInput, '1095000');
      await _tap(tester, SemanticsIds.wealthFormSaveButton);
      expect(repo.created!.followsMarket, isFalse);
      expect(repo.created!.currentPrice, '1095000');
    });

    testWidgets('gold is no mutual fund: the name says the type', (
      tester,
    ) async {
      final repo = _server(assets: const []);
      await form(tester, repo);
      String type(String k) => '${SemanticsIds.wealthFormClassItem}.$k';
      await _tap(tester, type('fund'));
      await enter(tester, SemanticsIds.wealthFormNameInput, 'Emas Antam');
      await tester.pumpAndSettle();
      expect(isSelected(tester, type('gold')), isTrue);
      expect(byId(type('fund')), findsNothing);

      // On purpose it can still be another one.
      await _tap(tester, type('gold'));
      await _tap(tester, type('fund'));
      expect(isSelected(tester, type('fund')), isTrue);
      expect(byId(SemanticsIds.wealthFormDetectedText), findsNothing);
    });

    testWidgets('a deposit and a debt send no quantity', (tester) async {
      final repo = _server(assets: const []);
      await form(tester, repo);

      await _tap(tester, '${SemanticsIds.wealthFormClassItem}.deposit');
      expect(byId(SemanticsIds.wealthFormSymbolInput), findsNothing);
      expect(byId(SemanticsIds.wealthFormQuantityInput), findsNothing);
      await enter(tester, SemanticsIds.wealthFormNameInput, 'Deposito Jago');
      await enter(tester, SemanticsIds.wealthFormBuyPriceInput, '7000000');
      await enter(tester, SemanticsIds.wealthFormNowPriceInput, '7050000');
      await enter(tester, SemanticsIds.wealthFormInterestInput, '4,5');
      await _tap(tester, SemanticsIds.wealthFormMaturityButton);
      // The app's own calendar, in the form; a year on is two taps away.
      expect(find.byType(Dialog), findsNothing);
      for (final part in ['months', 'next', '2027-12', '2027-12-17']) {
        await _tap(tester, '${SemanticsIds.wealthFormMaturityItem}.$part');
      }
      await _tap(tester, SemanticsIds.wealthFormSaveButton);

      final sent = repo.created!;
      expect(sent.klass, AssetClass.deposit);
      expect(sent.quantity, isNull);
      expect(sent.interestRatePct, '4.5');
      expect(sent.maturityDate, DateTime(2027, 12, 17));
      expect(sent.avgBuyPrice, '7000000');
      expect(sent.currentPrice, '7050000');
    });

    testWidgets('the asset limit says what to do and keeps the entries', (
      tester,
    ) async {
      final repo = _server(assets: const [])
        ..writeError = problemError(409, 'LIMIT_REACHED');
      await form(tester, repo);

      await enter(tester, SemanticsIds.wealthFormNameInput, 'Emas');
      await _tap(tester, '${SemanticsIds.wealthFormClassItem}.gold');
      await enter(tester, SemanticsIds.wealthFormQuantityInput, '5');
      await enter(tester, SemanticsIds.wealthFormNowPriceInput, '1450000');
      await _tap(tester, SemanticsIds.wealthFormSaveButton);

      expect(
        textIn(
          SemanticsIds.wealthFormErrorText,
          'Batas jumlah aset sudah tercapai. Arsipkan aset yang tidak lagi '
          'kamu pegang, lalu coba lagi.',
        ),
        findsOneWidget,
      );
      expect(textIn(SemanticsIds.wealthFormNameInput, 'Emas'), findsOneWidget);
      expect(saveEnabled(tester), isTrue);
    });

    testWidgets('a rate limit says how long to wait', (tester) async {
      final repo = _server(assets: const [])
        ..writeError = problemError(429, 'RATE_LIMITED', retryAfter: '30');
      await form(tester, repo);

      await enter(tester, SemanticsIds.wealthFormNameInput, 'Emas');
      await _tap(tester, '${SemanticsIds.wealthFormClassItem}.gold');
      await enter(tester, SemanticsIds.wealthFormQuantityInput, '5');
      await enter(tester, SemanticsIds.wealthFormNowPriceInput, '1450000');
      await _tap(tester, SemanticsIds.wealthFormSaveButton);

      expect(
        textIn(
          SemanticsIds.wealthFormErrorText,
          'Terlalu banyak percobaan. Coba lagi dalam 30 detik.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a server rejection marks the field and names the fix', (
      tester,
    ) async {
      final repo = _server(assets: const [])
        ..writeError = problemError(
          400,
          'VALIDATION_FAILED',
          errors: [
            {'field': 'currentPrice', 'code': 'INVALID'},
          ],
        );
      await form(tester, repo);

      await enter(tester, SemanticsIds.wealthFormNameInput, 'Emas');
      await _tap(tester, '${SemanticsIds.wealthFormClassItem}.gold');
      await enter(tester, SemanticsIds.wealthFormQuantityInput, '5');
      await enter(tester, SemanticsIds.wealthFormNowPriceInput, '1450000');
      await _tap(tester, SemanticsIds.wealthFormSaveButton);

      expect(byId(SemanticsIds.wealthFormErrorText), findsOneWidget);
      expect(_text('Isi jumlah yang valid, lebih dari 0.'), findsOneWidget);
    });

    testWidgets('a network failure keeps the form and can be retried', (
      tester,
    ) async {
      final repo = _server(assets: const [])..writeError = Exception('offline');
      await form(tester, repo);

      await enter(tester, SemanticsIds.wealthFormNameInput, 'Emas');
      await _tap(tester, '${SemanticsIds.wealthFormClassItem}.gold');
      await enter(tester, SemanticsIds.wealthFormQuantityInput, '5');
      await enter(tester, SemanticsIds.wealthFormNowPriceInput, '1450000');
      await _tap(tester, SemanticsIds.wealthFormSaveButton);
      expect(
        textIn(
          SemanticsIds.wealthFormErrorText,
          'Gagal terhubung ke server. Coba lagi.',
        ),
        findsOneWidget,
      );

      repo.writeError = null;
      await _tap(tester, SemanticsIds.wealthFormSaveButton);
      expect(repo.created, isNotNull);
      expect(byId(SemanticsIds.wealthFormSaveButton), findsNothing);
    });

    testWidgets('editing sends only what changed, with the version seen', (
      tester,
    ) async {
      final repo = _server(assets: [assetFixture('a1', version: 3)]);
      await form(tester, repo, '/wallet/assets/a1/edit');

      expect(_text('Ubah aset'), findsOneWidget);
      expect(
        find.textContaining('Jenis dan mata uang tidak bisa diubah'),
        findsOneWidget,
      );
      expect(byId('${SemanticsIds.wealthFormClassItem}.gold'), findsNothing);
      await enter(tester, SemanticsIds.wealthFormNowPriceInput, '10000');
      await _tap(tester, SemanticsIds.wealthFormSaveButton);

      expect(repo.patchedVersion, 3);
      expect(repo.patched!.currentPrice, '10000');
      expect(repo.patched!.name, isNull);
      expect(repo.patched!.quantity, isNull);
      expect(repo.patched!.avgBuyPrice, isNull);
    });

    testWidgets('saving an untouched edit changes nothing on the server', (
      tester,
    ) async {
      final repo = _server();
      await form(tester, repo, '/wallet/assets/a1/edit');

      await _tap(tester, SemanticsIds.wealthFormSaveButton);

      expect(repo.calls, isEmpty);
      expect(byId(SemanticsIds.wealthFormSaveButton), findsNothing);
    });

    testWidgets('clearing the buy price sends an empty string', (tester) async {
      final repo = _server();
      await form(tester, repo, '/wallet/assets/a1/edit');

      await enter(tester, SemanticsIds.wealthFormBuyPriceInput, '');
      await _tap(tester, SemanticsIds.wealthFormSaveButton);

      expect(repo.patched!.avgBuyPrice, '');
    });

    testWidgets(
      'a version conflict reloads and the next save uses the new one',
      (tester) async {
        final repo = _server(assets: [assetFixture('a1', version: 3)]);
        await form(tester, repo, '/wallet/assets/a1/edit');
        final loaded = repo.lists;

        // Another device saved meanwhile.
        repo.assets = [assetFixture('a1', version: 4)];
        repo.writeError = problemError(409, 'VERSION_CONFLICT');
        await enter(tester, SemanticsIds.wealthFormNameInput, 'BCA');
        await _tap(tester, SemanticsIds.wealthFormSaveButton);

        expect(byId(SemanticsIds.wealthFormErrorText), findsOneWidget);
        expect(
          find.textContaining('Aset ini diubah di tempat lain'),
          findsOneWidget,
        );
        expect(repo.lists, loaded + 1);
        // The typed name is still there.
        expect(find.text('BCA'), findsOneWidget);

        repo.writeError = null;
        await _tap(tester, SemanticsIds.wealthFormSaveButton);
        expect(repo.patchedVersion, 4);
        expect(repo.patched!.name, 'BCA');
      },
    );

    testWidgets('an asset archived elsewhere says so and offers the way back', (
      tester,
    ) async {
      final repo = _server();
      await form(tester, repo, '/wallet/assets/a1/edit');

      repo.assets = const [];
      repo.writeError = problemError(409, 'ARCHIVED');
      await enter(tester, SemanticsIds.wealthFormNameInput, 'BCA');
      await _tap(tester, SemanticsIds.wealthFormSaveButton);

      expect(
        textIn(
          SemanticsIds.wealthFormGoneText,
          'Aset ini sudah diarsipkan atau dihapus. Kembali ke daftar.',
        ),
        findsOneWidget,
      );
      expect(byId(SemanticsIds.wealthFormSaveButton), findsNothing);
      await _tap(tester, SemanticsIds.wealthFormBackButton);
      expect(_text('Belum ada investasi.'), findsOneWidget);
    });

    testWidgets('archiving asks first, and Cancel keeps the asset', (
      tester,
    ) async {
      final repo = _server();
      await form(tester, repo, '/wallet/assets/a1/edit');

      await _tap(tester, SemanticsIds.wealthFormArchiveButton);
      expect(_text('Arsipkan aset ini?'), findsOneWidget);
      expect(
        find.textContaining('Bank Central Asia tidak lagi dihitung'),
        findsOneWidget,
      );
      await _tap(tester, SemanticsIds.wealthFormArchiveCancelButton);
      expect(repo.calls, isEmpty);

      await _tap(tester, SemanticsIds.wealthFormArchiveButton);
      await _tap(tester, SemanticsIds.wealthFormArchiveConfirmButton);
      expect(repo.calls, ['archive:a1']);
      expect(byId(_row('a1')), findsNothing);
    });

    testWidgets('a failed archive stays on the page with a message', (
      tester,
    ) async {
      final repo = _server()..writeError = Exception('offline');
      await form(tester, repo, '/wallet/assets/a1/edit');

      await _tap(tester, SemanticsIds.wealthFormArchiveButton);
      await _tap(tester, SemanticsIds.wealthFormArchiveConfirmButton);

      expect(byId(SemanticsIds.wealthFormErrorText), findsOneWidget);
      expect(_text('Ubah aset'), findsOneWidget);
    });
  });

  group('look', () {
    testWidgets('English labels and dark mode build', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await _wealth(tester, sample: true, locale: 'en');

      expect(_text('Net worth'), findsOneWidget);
      expect(_text('Rate Dec 7'), findsOneWidget);
      expect(_text('5 g, price Dec 1'), findsOneWidget);
      expect(_text('+3.2%'), findsOneWidget);
      expect(_text('4.0% a year'), findsOneWidget);
    });

    testWidgets('large text on a small phone does not overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await _wealth(tester, sample: true);
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -3000),
      );
      await tester.pumpAndSettle();
      await _tap(tester, _row('deposit'));
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -3000),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
