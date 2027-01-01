import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/loading.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/home/presentation/home_flow.dart';
import 'package:simpul/features/home/presentation/home_transactions.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/wealth/domain/asset.dart';
import 'package:simpul/features/wealth/presentation/net_worth.dart';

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
      expect(byId(SemanticsIds.homeRateText), findsNothing);
      expect(repo.summariesAsked, ['IDR']);
    });

    testWidgets('no filter changes the size of the card', (tester) async {
      await _pump(
        tester,
        wealth: FakeWealthRepository(
          summaries: {'IDR': _idr(), 'USD': _usd()},
          assets: [
            Asset(
              id: 'emas',
              version: 1,
              klass: AssetClass.gold,
              name: 'Emas',
              quantity: '1',
              currentPrice: '1940000',
              currency: 'IDR',
              priceUpdatedAt: DateTime(2026, 12, 7),
              valueMinor: 1940000,
            ),
          ],
        ),
      );
      final size = tester.getSize(find.byType(NetWorthCard));
      for (final kinds in ['investments', 'cash', 'all']) {
        await _tap(tester, SemanticsIds.homeNetKindsButton);
        await _tap(tester, '${SemanticsIds.homeNetKindsButton}.$kinds');
        expect(tester.getSize(find.byType(NetWorthCard)), size, reason: kinds);
      }
    });

    testWidgets(
      'the USD chip converts net worth and the total; a tap tells the rate',
      (tester) async {
        final repo = await _pump(tester);
        await _tap(tester, '${SemanticsIds.homeCurrencyItem}.usd');

        expect(repo.summariesAsked, ['IDR', 'USD']);
        expect(
          textIn(SemanticsIds.homeNetWorthText, r'US$464,00'),
          findsOneWidget,
        );
        // The hero total follows, from the server's own conversion.
        expect(
          textIn(SemanticsIds.homeTotalText, r'US$344,62'),
          findsOneWidget,
        );
        // Only when asked for (ADR-0050).
        expect(byId(SemanticsIds.homeRateText), findsNothing);
        await _tap(tester, SemanticsIds.homeTotalText);
        expect(
          textIn(
            SemanticsIds.homeRateText,
            'Kurs acuan 7 Des: 1 USD = Rp 16.250',
          ),
          findsOneWidget,
        );
        await _tap(tester, SemanticsIds.homeTotalText);
        expect(byId(SemanticsIds.homeRateText), findsNothing);
        await _tap(tester, SemanticsIds.homeTotalText);

        await _tap(tester, '${SemanticsIds.homeCurrencyItem}.idr');
        expect(byId(SemanticsIds.homeRateText), findsNothing);
        await _tap(tester, SemanticsIds.homeTotalText);
        expect(byId(SemanticsIds.homeRateText), findsNothing);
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

    testWidgets('an old rate behind the assets alone is said too', (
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
              fx: _stamp(stale: true),
            ),
          },
        ),
      );

      expect(byId(SemanticsIds.homeRateStaleText), findsOneWidget);
      expect(byId(SemanticsIds.homeRateText), findsNothing);
    });

    testWidgets('the switch is in the top row and shows no ink', (
      tester,
    ) async {
      await _pump(tester);
      final usd = byId('${SemanticsIds.homeCurrencyItem}.usd');
      expect(
        tester.getCenter(usd).dy,
        closeTo(tester.getCenter(byId(SemanticsIds.homeAvatarButton)).dy, 1),
      );
      expect(
        find.descendant(
          of: find.byType(DisplayCurrencyToggle),
          matching: find.byType(InkResponse),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(NetWorthCard),
          matching: byId(SemanticsIds.homeOverviewButton),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the switch works from the keyboard and shows the focus', (
      tester,
    ) async {
      await _pump(tester);
      final ring = find.byKey(const ValueKey('currency.focus'));
      expect(ring, findsNothing);
      for (var i = 0; i < 12 && ring.evaluate().isEmpty; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
      }
      expect(ring, findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(textIn(SemanticsIds.homeTotalText, r'US$344,62'), findsOne);
    });

    for (final width in [320.0, 390.0]) {
      testWidgets('switching moves nothing at $width', (tester) async {
        tester.view.physicalSize = Size(width, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final repo = FakeWealthRepository(
          summaries: {
            // Wide enough to be scaled down in rupiah and not in dollars.
            'IDR': const WealthSummary(
              currency: 'IDR',
              accountsMinor: 987654321000,
              investmentsMinor: 0,
              debtsMinor: 0,
              netMinor: 987654321000,
            ),
            'USD': _usd(),
          },
        );
        await pumpApp(
          tester,
          FakeAuthRepository()..restored = fakeSession(),
          money: FakeMoneyRepository(
            MoneyView(
              currency: 'IDR',
              wallets: const [
                WalletView(
                  id: 'a',
                  institutionCode: 'jago',
                  institutionName: 'Jago',
                  name: 'Utama',
                  currency: 'IDR',
                  budgeted: true,
                  balanceMinor: 987654321000,
                  freeFundsMinor: 987654321000,
                ),
              ],
              budgets: const [
                BudgetView(
                  id: 'e1',
                  name: 'Makan',
                  remainingMinor: 98765432100,
                  limitMinor: 98765432100,
                ),
              ],
              freeFundsMinor: 987654321000,
              incomeMinor: 98765432100,
              spentMinor: 98765432100,
              periodStart: DateTime(2026, 12),
              periodEnd: DateTime(2026, 12, 31),
            ),
          ),
          wealth: repo,
        );
        List<Rect> places() => [
          for (final f in [
            byId(SemanticsIds.homeActiveCardButton),
            find.byType(NetWorthCard),
            byId('${SemanticsIds.homeTile}.budgets'),
            find.byType(HomeFlowCard),
            find.byType(HomeTransactions),
          ])
            tester.getRect(f),
        ];
        final before = places();
        repo.gate = Completer<void>();
        await tester.tap(byId('${SemanticsIds.homeCurrencyItem}.usd'));
        await tester.pump(const Duration(milliseconds: 100));
        expect(places(), before, reason: 'while it loads');
        repo.gate!.complete();
        await tester.pumpAndSettle();
        expect(textIn(SemanticsIds.homeTotalText, r'US$344,62'), findsOne);
        expect(places(), before);
        await _tap(tester, SemanticsIds.homeTotalText);
        expect(byId(SemanticsIds.homeRateText), findsOneWidget);
        expect(places(), before, reason: 'with the rate');
        expect(tester.takeException(), isNull);
      });
    }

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
      // The splash and the restore take a few frames; the skeleton is ours.
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(byId(SemanticsIds.homeNetWorthText), findsNothing);
      expect(find.byType(Loading), findsOneWidget);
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

  testWidgets('the Wallet tab total follows the toggle, assets included', (
    tester,
  ) async {
    await _pump(tester, wallet: true);
    expect(textIn(SemanticsIds.walletTotalText, 'Rp 7.540.000'), findsOne);

    await _tap(tester, '${SemanticsIds.walletCurrencyItem}.usd');
    expect(textIn(SemanticsIds.walletTotalText, r'US$464,00'), findsOne);

    await _tap(tester, '${SemanticsIds.walletCurrencyItem}.idr');
    expect(textIn(SemanticsIds.walletTotalText, 'Rp 7.540.000'), findsOne);
  });

  for (final (page, wallet, eye, usd) in [
    (
      'Wallet',
      true,
      SemanticsIds.walletHideButton,
      '${SemanticsIds.walletCurrencyItem}.usd',
    ),
    (
      'Home',
      false,
      SemanticsIds.homeHideButton,
      '${SemanticsIds.homeCurrencyItem}.usd',
    ),
  ]) {
    testWidgets('on $page the eye does not move with the figure', (
      tester,
    ) async {
      await _pump(tester, wallet: wallet);
      final before = tester.getRect(byId(eye));
      // At the far right of its page.
      final page = tester.getRect(find.byType(Scaffold).last);
      expect(page.right - before.right, inInclusiveRange(0, 200));
      await tester.tap(byId(usd));
      await tester.pumpAndSettle();
      expect(tester.getRect(byId(eye)), before);
    });
  }

  testWidgets('beside the total nothing asks for the rate', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(tester);
    await tester.tap(byId('${SemanticsIds.homeCurrencyItem}.usd'));
    await tester.pumpAndSettle();
    final figure = tester.getRect(
      textIn(SemanticsIds.homeTotalText, r'US$344,62'),
    );
    expect(
      tester.getRect(byId(SemanticsIds.homeTotalText)).width,
      closeTo(figure.width, 2),
    );
  });

  testWidgets('the total of Home changes smoothly, both ways', (tester) async {
    await _pump(tester);
    for (final (to, from) in [('usd', 'Rp 5.600.000'), ('idr', r'US$344,62')]) {
      await tester.tap(byId('${SemanticsIds.homeCurrencyItem}.$to'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(textIn(SemanticsIds.homeTotalText, from), findsOne);
      await tester.pumpAndSettle();
      expect(textIn(SemanticsIds.homeTotalText, from), findsNothing);
    }
  });

  testWidgets('the Wallet keeps its figures until the conversion is here', (
    tester,
  ) async {
    final repo = await _pump(tester, wallet: true);
    final card = tester.getRect(byId(SemanticsIds.walletAddButton));

    repo.gate = Completer<void>();
    await tester.tap(byId('${SemanticsIds.walletCurrencyItem}.usd'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(textIn(SemanticsIds.walletTotalText, 'Rp 7.540.000'), findsOne);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(tester.getRect(byId(SemanticsIds.walletAddButton)), card);

    repo.gate!.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // Both, on their way out and in.
    expect(textIn(SemanticsIds.walletTotalText, 'Rp 7.540.000'), findsOne);
    expect(textIn(SemanticsIds.walletTotalText, r'US$464,00'), findsOne);
    expect(tester.getRect(byId(SemanticsIds.walletAddButton)), card);
    await tester.pumpAndSettle();
    expect(textIn(SemanticsIds.walletTotalText, 'Rp 7.540.000'), findsNothing);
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
