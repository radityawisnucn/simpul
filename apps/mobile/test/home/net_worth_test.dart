import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/wealth/domain/asset.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/fake_wealth_repository.dart';
import '../support/pump_app.dart';

const _wallet = WalletView(
  id: 'a',
  institutionCode: 'jago',
  institutionName: 'Jago',
  name: 'Utama',
  currency: 'IDR',
  budgeted: true,
  balanceMinor: 5600000,
  freeFundsMinor: 5600000,
);

const _view = MoneyView(
  currency: 'IDR',
  wallets: [_wallet],
  budgets: [],
  freeFundsMinor: 5600000,
);

FxStamp _stamp({bool stale = false}) =>
    FxStamp(rate: '16250', rateDate: DateTime(2026, 12, 7), stale: stale);

WealthSummary _idr() => const WealthSummary(
  currency: 'IDR',
  accountsMinor: 5600000,
  investmentsMinor: 1940000,
  debtsMinor: 0,
  netMinor: 7540000,
);

WealthSummary _usd({bool stale = false}) => WealthSummary(
  currency: 'USD',
  accountsMinor: 34462,
  investmentsMinor: 11938,
  debtsMinor: 0,
  netMinor: 46400,
  fx: _stamp(stale: stale),
);

/// A server user on Home, or on the Wallet tab.
Future<FakeWealthRepository> _pump(
  WidgetTester tester, {
  FakeWealthRepository? wealth,
  bool wallet = false,
}) async {
  final repo =
      wealth ?? FakeWealthRepository(summaries: {'IDR': _idr(), 'USD': _usd()});
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    money: FakeMoneyRepository(_view),
    wealth: repo,
  );
  if (wallet) {
    await tester.tap(byId(SemanticsIds.navWalletTab));
    await tester.pumpAndSettle();
  }
  return repo;
}

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

void main() {
  group('Home', () {
    testWidgets('shows net worth in the base currency', (tester) async {
      final repo = await _pump(tester);

      expect(
        textIn(SemanticsIds.homeNetWorthText, 'Rp 7.540.000'),
        findsOneWidget,
      );
      expect(byId(SemanticsIds.homeNetWorthRateText), findsNothing);
      expect(repo.summariesAsked, ['IDR']);
    });

    testWidgets(
      'the USD chip converts net worth and the total, with the rate',
      (tester) async {
        final repo = await _pump(tester);
        await _tap(tester, '${SemanticsIds.homeCurrencyItem}.usd');

        expect(repo.summariesAsked, ['IDR', 'USD']);
        expect(
          textIn(SemanticsIds.homeNetWorthText, r'US$464,00'),
          findsOneWidget,
        );
        // The rate is said once, under the hero total.
        expect(byId(SemanticsIds.homeNetWorthRateText), findsNothing);
        // The hero total follows, from the server's own conversion.
        expect(
          textIn(SemanticsIds.homeTotalText, r'US$344,62'),
          findsOneWidget,
        );
        expect(
          textIn(
            SemanticsIds.homeRateText,
            'Kurs acuan 7 Des: 1 USD = Rp 16.250',
          ),
          findsOneWidget,
        );

        await _tap(tester, '${SemanticsIds.homeCurrencyItem}.idr');
        expect(
          textIn(SemanticsIds.homeNetWorthText, 'Rp 7.540.000'),
          findsOneWidget,
        );
        expect(textIn(SemanticsIds.homeTotalText, 'Rp 5.600.000'), findsOne);
      },
    );

    testWidgets('an old rate says so in words', (tester) async {
      await _pump(
        tester,
        wealth: FakeWealthRepository(
          summaries: {'IDR': _idr(), 'USD': _usd(stale: true)},
        ),
      );
      await _tap(tester, '${SemanticsIds.homeCurrencyItem}.usd');

      expect(byId(SemanticsIds.homeRateStaleText), findsOneWidget);
      expect(byId(SemanticsIds.homeNetWorthRateStaleText), findsNothing);
    });

    testWidgets('the Total card and the toggle follow the shown currency', (
      tester,
    ) async {
      await _pump(tester);
      await _tap(tester, SemanticsIds.homeActiveCardButton);
      await _tap(tester, '${SemanticsIds.homeCardOptionItem}.total');
      expect(
        textIn(SemanticsIds.homeActiveCardButton, 'Rp 5.600.000'),
        findsOne,
      );

      await _tap(tester, '${SemanticsIds.homeCurrencyItem}.usd');
      expect(textIn(SemanticsIds.homeActiveCardButton, r'US$344,62'), findsOne);
    });

    testWidgets('the toggle is at least 48 high to tap', (tester) async {
      await _pump(tester);
      final size = tester.getSize(byId('${SemanticsIds.homeCurrencyItem}.usd'));
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('a rate the hero does not show is said in the net worth card', (
      tester,
    ) async {
      // Assets in dollars need a rate; the Wallets alone do not.
      await _pump(
        tester,
        wealth: FakeWealthRepository(
          summaries: {
            'IDR': WealthSummary(
              currency: 'IDR',
              accountsMinor: 5600000,
              investmentsMinor: 1940000,
              debtsMinor: 0,
              netMinor: 7540000,
              fx: _stamp(),
            ),
          },
        ),
      );

      expect(byId(SemanticsIds.homeRateText), findsNothing);
      expect(byId(SemanticsIds.homeNetWorthRateText), findsOneWidget);
    });

    testWidgets('loading shows a spinner, not a figure', (tester) async {
      final gate = Completer<void>();
      final repo = FakeWealthRepository(summaries: {'IDR': _idr()});
      await tester.pumpWidget(
        appUnderTest(
          FakeAuthRepository()..restored = fakeSession(),
          money: FakeMoneyRepository(_view),
          wealth: repo..gate = gate,
        ),
      );
      // The splash and the restore take a few frames; the spinner is ours.
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(byId(SemanticsIds.homeNetWorthText), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(byId(SemanticsIds.homeNetWorthText), findsOneWidget);
    });

    testWidgets('FX_UNAVAILABLE says why and offers the base currency', (
      tester,
    ) async {
      final repo = await _pump(tester);
      repo.summaryErrors['USD'] = problemError(503, 'FX_UNAVAILABLE');
      await _tap(tester, '${SemanticsIds.homeCurrencyItem}.usd');

      expect(byId(SemanticsIds.homeNetWorthErrorText), findsOneWidget);
      expect(find.textContaining('Kurs USD/IDR belum tersimpan'), findsOne);
      expect(byId(SemanticsIds.homeNetWorthText), findsNothing);
      // The total stays in the base currency until the rate is there, and
      // the hero says so.
      expect(textIn(SemanticsIds.homeTotalText, 'Rp 5.600.000'), findsOne);
      expect(
        textIn(SemanticsIds.homeTotalHintText, 'Total ditampilkan dalam IDR'),
        findsOneWidget,
      );

      await _tap(tester, SemanticsIds.homeNetWorthBaseButton);
      expect(byId(SemanticsIds.homeNetWorthErrorText), findsNothing);
      expect(byId(SemanticsIds.homeTotalHintText), findsNothing);
      expect(textIn(SemanticsIds.homeNetWorthText, 'Rp 7.540.000'), findsOne);
    });

    testWidgets('a failed summary retries and recovers', (tester) async {
      final repo = FakeWealthRepository(summaries: {'IDR': _idr()})
        ..summaryError = problemError(500, 'INTERNAL');
      await _pump(tester, wealth: repo);

      expect(byId(SemanticsIds.homeNetWorthErrorText), findsOneWidget);
      expect(byId(SemanticsIds.homeNetWorthBaseButton), findsNothing);

      repo.summaryError = null;
      await _tap(tester, SemanticsIds.homeNetWorthRetryButton);
      expect(textIn(SemanticsIds.homeNetWorthText, 'Rp 7.540.000'), findsOne);
    });
  });

  testWidgets('the Wallet tab total follows the toggle, with its rate', (
    tester,
  ) async {
    await _pump(tester, wallet: true);
    expect(textIn(SemanticsIds.walletTotalText, 'Rp 5.600.000'), findsOne);

    await _tap(tester, '${SemanticsIds.walletCurrencyItem}.usd');
    expect(textIn(SemanticsIds.walletTotalText, r'US$344,62'), findsOne);
    expect(
      textIn(
        SemanticsIds.walletRateText,
        'Kurs acuan 7 Des: 1 USD = Rp 16.250',
      ),
      findsOneWidget,
    );

    await _tap(tester, '${SemanticsIds.walletCurrencyItem}.idr');
    expect(textIn(SemanticsIds.walletTotalText, 'Rp 5.600.000'), findsOne);
  });

  testWidgets('the Wallet total shows progress while the conversion loads', (
    tester,
  ) async {
    final repo = await _pump(tester, wallet: true);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    repo.gate = Completer<void>();
    await tester.tap(byId('${SemanticsIds.walletCurrencyItem}.usd'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    repo.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(textIn(SemanticsIds.walletTotalText, r'US$344,62'), findsOne);
  });

  testWidgets('FX_UNAVAILABLE leaves the Wallet total in the base currency', (
    tester,
  ) async {
    final repo = await _pump(tester, wallet: true);
    repo.summaryErrors['USD'] = problemError(503, 'FX_UNAVAILABLE');
    await _tap(tester, '${SemanticsIds.walletCurrencyItem}.usd');

    expect(textIn(SemanticsIds.walletTotalText, 'Rp 5.600.000'), findsOne);
    expect(find.textContaining('Kurs USD/IDR belum tersimpan'), findsOne);
  });

  testWidgets('a demo on sample data has no toggle and calls no server', (
    tester,
  ) async {
    final repo = FakeWealthRepository(summaries: {'IDR': _idr()});
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      money: FakeMoneyRepository(_view),
      wealth: repo,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    repo.summariesAsked.clear();
    container.read(sampleDataProvider.notifier).use();
    await tester.pumpAndSettle();

    expect(
      find.bySemanticsIdentifier(RegExp(r'^home\.currency\.item')),
      findsNothing,
    );
    expect(byId(SemanticsIds.homeNetWorthText), findsNothing);
    expect(repo.summariesAsked, isEmpty);

    await tester.tap(byId(SemanticsIds.navWalletTab));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsIdentifier(RegExp(r'^wallet\.currency\.item')),
      findsNothing,
    );
  });
}
