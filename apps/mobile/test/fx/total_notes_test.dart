import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/wealth/domain/asset.dart' show FxStamp;

import 'package:simpul/features/wealth/presentation/wealth_controller.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

const _idr = WalletView(
  id: 'a',
  institutionCode: 'jago',
  institutionName: 'Jago',
  name: 'Utama',
  currency: 'IDR',
  budgeted: true,
  balanceMinor: 1000000,
  freeFundsMinor: 1000000,
);
const _usd = WalletView(
  id: 'b',
  institutionCode: 'wise',
  institutionName: 'Wise',
  name: 'Dolar',
  currency: 'USD',
  budgeted: false,
  balanceMinor: 25000,
  freeFundsMinor: 0,
);

FxStamp _stamp({bool stale = false}) =>
    FxStamp(rate: '16250', rateDate: DateTime(2026, 12, 7), stale: stale);

MoneyView _view({
  List<WalletView> wallets = const [_idr, _usd],
  FxStamp? fx,
  int? converted,
  int excluded = 0,
  bool approximated = false,
}) => MoneyView(
  sample: true,
  currency: 'IDR',
  wallets: wallets,
  budgets: const [],
  freeFundsMinor: 1000000,
  fx: fx,
  convertedTotalMinor: converted,
  foreignExcludedCount: excluded,
  approximated: approximated,
);

Future<void> _pump(WidgetTester tester, MoneyView view, {String? tab}) async {
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    overrides: [
      moneyViewProvider.overrideWithValue(view),
      serverUserProvider.overrideWithValue(null),
      // No summary: the Wallet tab shows the Wallets' own total.
      wealthSummaryProvider.overrideWith(
        (ref, currency) => throw problemError(500, 'X'),
      ),
    ],
  );
  if (tab != null) {
    await tester.tap(byId(tab));
    await tester.pumpAndSettle();
  }
}

void main() {
  for (final (name, tab, total, rate, stale, note) in [
    (
      'Home',
      null,
      SemanticsIds.homeTotalText,
      SemanticsIds.homeRateText,
      SemanticsIds.homeRateStaleText,
      SemanticsIds.homeTotalNoteText,
    ),
    (
      'the Wallet tab',
      SemanticsIds.navWalletTab,
      SemanticsIds.walletTotalText,
      null,
      SemanticsIds.walletRateStaleText,
      SemanticsIds.walletTotalNoteText,
    ),
  ]) {
    group(name, () {
      testWidgets('shows the converted total with the rate behind it', (
        tester,
      ) async {
        await _pump(tester, _view(fx: _stamp(), converted: 5062500), tab: tab);

        expect(textIn(total, 'Rp 5.062.500'), findsOneWidget);
        if (rate != null) {
          expect(
            textIn(rate, 'Kurs acuan 7 Des: 1 USD = Rp 16.250'),
            findsOneWidget,
          );
        }
        expect(byId(stale), findsNothing);
        expect(byId(note), findsNothing);
      });

      testWidgets('says in words that the rate is old', (tester) async {
        await _pump(
          tester,
          _view(fx: _stamp(stale: true), converted: 5062500),
          tab: tab,
        );

        expect(
          textIn(stale, 'Kurs acuan dari 7 Des, lebih dari 4 hari lalu.'),
          findsOneWidget,
        );
      });

      testWidgets('with no rate leaves the dollar Wallet out and says so', (
        tester,
      ) async {
        await _pump(tester, _view(), tab: tab);

        expect(textIn(total, 'Rp 1.000.000'), findsOneWidget);
        expect(byId(note), findsOneWidget);
        if (rate != null) expect(byId(rate), findsNothing);
      });

      testWidgets('one currency shows no rate and no note', (tester) async {
        await _pump(tester, _view(wallets: const [_idr]), tab: tab);

        if (rate != null) expect(byId(rate), findsNothing);
        expect(byId(note), findsNothing);
      });
    });
  }

  testWidgets('Home and the Wallet tab fit a small phone with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final view = _view(
      fx: _stamp(stale: true),
      converted: 5062500,
      excluded: 12,
      approximated: true,
    );
    await _pump(tester, view);
    expect(tester.takeException(), isNull);
    await tester.tap(byId(SemanticsIds.navWalletTab));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  group('the period figures on Home', () {
    testWidgets('count the foreign journals they left out', (tester) async {
      await _pump(tester, _view(excluded: 3));

      expect(
        textIn(
          SemanticsIds.homeFlowNoteText,
          '3 transaksi mata uang asing belum dihitung.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('say when they used the nearest rate', (tester) async {
      await _pump(tester, _view(approximated: true));

      expect(
        textIn(
          SemanticsIds.homeFlowNoteText,
          'Sebagian jumlah memakai kurs terdekat yang tersedia.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('are quiet when nothing was left out', (tester) async {
      await _pump(tester, _view());

      expect(byId(SemanticsIds.homeFlowNoteText), findsNothing);
    });
  });
}
