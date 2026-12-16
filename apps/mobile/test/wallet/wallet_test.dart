import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

/// Signed in, on the Wallet tab.
Future<ProviderContainer> _wallet(
  WidgetTester tester, [
  MoneyView? view,
]) async {
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    overrides: [if (view != null) moneyViewProvider.overrideWithValue(view)],
  );
  await _tap(tester, SemanticsIds.navWalletTab);
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

String _card(String id) => '${SemanticsIds.walletCardItem}.$id';

const _draft = SetupDraft(
  wallets: [
    SetupWallet(
      id: 'w1',
      name: 'Utama',
      institutionCode: 'jago',
      institutionName: 'Jago',
      type: WalletType.bank,
      currency: 'IDR',
      budgeted: true,
      balanceMinor: 3250000,
      pockets: [
        SetupPocket(id: 'p1', name: 'Harian', amountMinor: 1250000),
        SetupPocket(id: 'p2', name: 'Tabungan', amountMinor: 2000000),
      ],
    ),
  ],
  budgets: [
    SetupBudget(
      id: 'b1',
      leafId: 'p1',
      name: 'Makan',
      kind: BudgetKind.limit,
      amountMinor: 620000,
    ),
  ],
);

const _huge = 999999999999;
const _hugeView = MoneyView(
  currency: 'IDR',
  freeFundsMinor: _huge,
  budgets: [],
  wallets: [
    WalletView(
      id: 'w1',
      institutionCode: 'neo',
      institutionName: 'Bank Neo Commerce',
      name: 'Tabungan jangka panjang keluarga',
      currency: 'IDR',
      budgeted: true,
      balanceMinor: _huge,
      freeFundsMinor: 0,
      pockets: [
        PocketView(
          name: 'Dana pendidikan anak-anak',
          balanceMinor: _huge,
          freeFundsMinor: _huge,
          budgets: [
            BudgetView(
              name: 'Hiburan',
              remainingMinor: -_huge,
              limitMinor: _huge,
            ),
            BudgetView(
              name: 'Uang sekolah',
              remainingMinor: _huge,
              limitMinor: _huge,
              target: true,
            ),
          ],
        ),
      ],
    ),
  ],
);

void main() {
  testWidgets('the Wallet tab lists the total, the counts and every card', (
    tester,
  ) async {
    await _wallet(tester, sampleMoneyView);

    expect(
      textIn(SemanticsIds.walletTotalText, 'Rp 5.600.000'),
      findsOneWidget,
    );
    expect(find.text('Total aset'), findsOneWidget);
    expect(find.text('3 wallet · 2 pocket · 6 budget'), findsOneWidget);
    expect(textIn(_card('s1'), 'Utama'), findsOneWidget);
    expect(textIn(_card('s1'), 'Rp 3.250.000'), findsOneWidget);
    expect(textIn(_card('s1'), '2 pocket'), findsOneWidget);
    expect(textIn(_card('s2'), 'tanpa pocket'), findsOneWidget);
    // The first Wallet lies in front, at the bottom of the stack.
    expect(
      tester.getTopLeft(byId(_card('s1'))).dy,
      greaterThan(tester.getTopLeft(byId(_card('s3'))).dy),
    );
    expect(
      find.text('Ketuk kartu untuk melihat pocket dan budget di dalamnya.'),
      findsOneWidget,
    );
  });

  testWidgets('the server fills the Wallet tab', (tester) async {
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      money: FakeMoneyRepository(MoneyView.fromDraft(_draft)),
    );
    await _tap(tester, SemanticsIds.navWalletTab);

    expect(
      textIn(SemanticsIds.walletTotalText, 'Rp 3.250.000'),
      findsOneWidget,
    );
    expect(find.text('1 wallet · 2 pocket · 1 budget'), findsOneWidget);
    expect(textIn(_card('w1'), '2 pocket'), findsOneWidget);
  });

  testWidgets('no wallets shows one sentence and nothing to tap', (
    tester,
  ) async {
    await _wallet(tester);

    expect(find.text('Belum ada wallet.'), findsOneWidget);
    expect(byId(SemanticsIds.walletTotalText), findsNothing);
    expect(find.text('Total aset'), findsNothing);
  });

  testWidgets('a card opens its pockets and budgets under the bar', (
    tester,
  ) async {
    await _wallet(tester, sampleMoneyView);
    await _tap(tester, _card('s1'));

    expect(find.text('Jago · Utama'), findsOneWidget);
    expect(byId(SemanticsIds.navWalletTab), findsOneWidget);
    for (final text in [
      'Pocket Harian',
      'Dana Bebas Rp 410.000',
      'Rp 1.250.000',
      'Makan',
      'tersisa dari Rp 1.800.000',
      'Rp 620.000',
      'Pocket Tabungan',
      'Dana Bebas Rp 0',
      'Dana Darurat',
      'target Rp 6.000.000',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }

    await _tap(tester, SemanticsIds.walletDetailBackButton);
    expect(byId(SemanticsIds.walletTotalText), findsOneWidget);
  });

  testWidgets('a wallet without pockets lists its budgets and Dana Bebas', (
    tester,
  ) async {
    await _wallet(tester, sampleMoneyView);
    await _tap(tester, _card('s2'));

    expect(find.text('BCA · Gaji'), findsOneWidget);
    expect(find.text('Dana Bebas'), findsOneWidget);
    expect(find.text('Rp 2.040.000'), findsOneWidget);
    expect(find.text('Hiburan'), findsOneWidget);
    expect(find.text('Lewat limit Rp 85.000'), findsOneWidget);
    expect(find.textContaining('Pocket '), findsNothing);
  });

  testWidgets('a tracking wallet has no Dana Bebas', (tester) async {
    await _wallet(
      tester,
      const MoneyView(
        currency: 'IDR',
        freeFundsMinor: 0,
        budgets: [],
        wallets: [
          WalletView(
            id: 'w1',
            institutionCode: 'bibit',
            institutionName: 'Bibit',
            name: 'Utama',
            currency: 'IDR',
            budgeted: false,
            balanceMinor: 100,
            freeFundsMinor: 0,
          ),
        ],
      ),
    );
    await _tap(tester, _card('w1'));

    expect(find.text('Bibit · Utama'), findsOneWidget);
    expect(find.textContaining('Dana Bebas'), findsNothing);
  });

  testWidgets('an unknown wallet id goes back to the list', (tester) async {
    final container = await _wallet(tester, sampleMoneyView);
    container.read(routerProvider).go('/wallet/nope');
    await tester.pumpAndSettle();

    expect(byId(SemanticsIds.walletTotalText), findsOneWidget);
    expect(byId(SemanticsIds.walletDetailBackButton), findsNothing);
  });

  testWidgets('large text on a small phone does not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _wallet(tester, _hugeView);
    await _tap(tester, _card('w1'));
    expect(byId(SemanticsIds.walletDetailBackButton), findsOneWidget);
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -2000),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('dark mode builds', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await _wallet(tester, sampleMoneyView);
    await _tap(tester, _card('s1'));
    expect(find.text('Pocket Harian'), findsOneWidget);
  });
}
