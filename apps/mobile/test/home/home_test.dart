import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';
import 'package:simpul/features/setup/presentation/setup_controller.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

Future<void> _home(WidgetTester tester, [MoneyView? view]) => pumpApp(
  tester,
  FakeAuthRepository()..restored = fakeSession(displayName: 'Rani'),
  overrides: [
    if (view != null) ...[
      moneyViewProvider.overrideWithValue(view),
      // An injected view is not the server's: its transactions show, as in
      // the sample (server mode lists the journals of the server).
      serverUserProvider.overrideWithValue(null),
    ],
  ],
);

String _card(String id) => '${SemanticsIds.homeCardOptionItem}.$id';

void _smallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

const _huge = 999999999999;
const _hugeView = MoneyView(
  sample: true,
  currency: 'IDR',
  freeFundsMinor: _huge,
  spentMinor: _huge,
  incomeMinor: 1,
  plannedIncomeMinor: 1,
  safePerDayMinor: _huge,
  budgets: [
    BudgetView(name: 'Makan', remainingMinor: _huge, limitMinor: _huge),
    BudgetView(name: 'Hiburan', remainingMinor: -_huge, limitMinor: _huge),
  ],
  wallets: [
    WalletView(
      id: 'w1',
      institutionCode: 'jago',
      institutionName: 'Bank Neo Commerce',
      name: 'Tabungan jangka panjang keluarga',
      currency: 'IDR',
      budgeted: true,
      balanceMinor: _huge,
      freeFundsMinor: 0,
      digits: '4821',
    ),
  ],
  transactions: [
    TransactionView(
      title: 'Pembayaran sangat panjang sekali',
      detail: 'Bank Neo Commerce · Dana Bebas',
      amountMinor: _huge,
    ),
  ],
);

void main() {
  testWidgets('a finished setup shows the saved total and no transactions', (
    tester,
  ) async {
    const wallet = SetupWallet(
      id: 'w1',
      name: 'Utama',
      institutionCode: 'jago',
      institutionName: 'Jago',
      type: WalletType.bank,
      currency: 'IDR',
      budgeted: true,
      balanceMinor: 3250000,
    );
    // The server answers with what the wizard saved.
    final money = FakeMoneyRepository(
      MoneyView.fromDraft(const SetupDraft().saveWallet(wallet)),
    );
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(isOnboarded: false),
      money: money,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    container
        .read(setupControllerProvider.notifier)
        .apply((d) => d.saveWallet(wallet));
    container.read(routerProvider).go('/setup/done');
    await tester.pumpAndSettle();
    await _tap(tester, SemanticsIds.setupDoneHomeButton);

    expect(money.loads, 1);
    expect(textIn(SemanticsIds.homeTotalText, 'Rp 3.250.000'), findsOneWidget);
    // No per-day part: that number comes from the server (BR-46).
    expect(find.text('Dana Bebas Rp 3.250.000'), findsOneWidget);
    expect(find.text('Belum ada transaksi.'), findsOneWidget);
    expect(find.text('Data contoh'), findsNothing);
    expect(find.text('0%'), findsNWidgets(2));

    await _tap(tester, SemanticsIds.homeRecordButton);
    expect(byId(SemanticsIds.addSaveButton), findsOneWidget);
  });

  testWidgets('sample numbers fill every block', (tester) async {
    await _home(tester, sampleMoneyView);

    expect(find.text('62%'), findsOneWidget);
    expect(find.text('85%'), findsOneWidget);
    // Closed, the Budgets are one sum; open, one row each.
    expect(find.text('tersisa dari Rp 1.800.000'), findsNothing);
    await _tap(tester, '${SemanticsIds.homeTile}.budgets');
    expect(find.text('tersisa dari Rp 1.800.000'), findsOneWidget);
    // Hiburan is on the other card.
    expect(find.text('Lewat limit Rp 85.000'), findsNothing);
    await _tap(tester, SemanticsIds.homeBudgetsCloseButton);
    await _tap(tester, SemanticsIds.homeActiveCardButton);
    await _tap(tester, _card('total'));
    await _tap(tester, '${SemanticsIds.homeTile}.budgets');
    expect(find.text('Lewat limit Rp 85.000'), findsOneWidget);
    await _tap(tester, SemanticsIds.homeBudgetsCloseButton);
    expect(find.text('+Rp 7.500.000'), findsOneWidget);
    expect(find.text('-Rp 25.000'), findsOneWidget);
    expect(find.text('Belum ada transaksi.'), findsNothing);
  });

  testWidgets('negative Free Funds are called short', (tester) async {
    await _home(
      tester,
      const MoneyView(
        currency: 'IDR',
        wallets: [],
        budgets: [],
        freeFundsMinor: -240000,
        safePerDayMinor: 1000,
      ),
    );

    expect(find.text('Dana Bebas kurang Rp 240.000'), findsOneWidget);
    expect(find.textContaining('per hari'), findsNothing);
  });

  testWidgets('the card picks the active card', (tester) async {
    await _home(tester, sampleMoneyView);
    expect(
      textIn(SemanticsIds.homeActiveCardButton, 'Jago · Utama'),
      findsOneWidget,
    );

    await _tap(tester, SemanticsIds.homeActiveCardButton);
    await _tap(tester, _card('s2'));
    expect(
      textIn(SemanticsIds.homeActiveCardButton, 'BCA · Gaji'),
      findsOneWidget,
    );
    expect(
      textIn(SemanticsIds.homeActiveCardButton, 'Rp 2.350.000'),
      findsOneWidget,
    );

    await _tap(tester, SemanticsIds.homeActiveCardButton);
    await _tap(tester, _card('total'));
    expect(
      textIn(SemanticsIds.homeActiveCardButton, 'Total aset'),
      findsOneWidget,
    );
    expect(
      textIn(SemanticsIds.homeActiveCardButton, 'Rp 9.662.500'),
      findsOneWidget,
    );
  });

  testWidgets('the sheet leads to the Wallet tab', (tester) async {
    await _home(tester, sampleMoneyView);
    await _tap(tester, SemanticsIds.homeActiveCardButton);
    await _tap(tester, SemanticsIds.homeManageWalletsButton);

    expect(find.text('Pilih kartu aktif'), findsNothing);
    expect(byId(SemanticsIds.homeActiveCardButton), findsNothing);
  });

  testWidgets('fits a small phone with large text and huge amounts', (
    tester,
  ) async {
    _smallPhone(tester);
    await _home(tester, _hugeView);
    expect(tester.takeException(), isNull);

    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -3000),
    );
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 3000),
    );
    await tester.pumpAndSettle();
    await _tap(tester, SemanticsIds.homeActiveCardButton);
    expect(tester.takeException(), isNull);
  });

  testWidgets('builds in dark mode', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await _home(tester, sampleMoneyView);
    await _tap(tester, SemanticsIds.homeActiveCardButton);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Home offers Alokasikan with Free Funds and opens the screen', (
    tester,
  ) async {
    await _home(tester, sampleMoneyView);
    await _tap(tester, SemanticsIds.homeAllocateButton);

    expect(find.text('Bagikan pemasukan'), findsOneWidget);
    expect(byId(SemanticsIds.allocateSaveButton), findsOneWidget);
  });

  testWidgets('Home hides Alokasikan at zero Free Funds', (tester) async {
    await _home(tester, sampleMoneyView.copyWith(freeFundsMinor: 0));

    expect(byId(SemanticsIds.homeAllocateButton), findsNothing);
  });

  for (final (locale, text) in [
    (const Locale('id'), 'Periode 25 Nov – 24 Des'),
    (const Locale('en'), 'Period Nov 25 – Dec 24'),
  ]) {
    testWidgets(
      'Home names the period of its figures in ${locale.languageCode}',
      (tester) async {
        await pumpApp(
          tester,
          FakeAuthRepository()..restored = fakeSession(displayName: 'Rani'),
          locale: locale,
          overrides: [
            moneyViewProvider.overrideWithValue(
              sampleMoneyView.copyWith(
                periodStart: DateTime(2026, 11, 25),
                periodEnd: DateTime(2026, 12, 24),
              ),
            ),
            serverUserProvider.overrideWithValue(null),
          ],
        );

        expect(textIn(SemanticsIds.homePeriodText, text), findsOneWidget);
      },
    );
  }

  testWidgets('Home has no period label without a period', (tester) async {
    await _home(tester, sampleMoneyView);

    expect(byId(SemanticsIds.homePeriodText), findsNothing);
  });
}
