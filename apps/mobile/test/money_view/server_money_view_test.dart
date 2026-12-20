import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/app.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul/features/auth/presentation/session_controller.dart';
import 'package:simpul/features/money/data/money_mapper.dart';
import 'package:simpul/features/money/data/money_repository.dart';
import 'package:simpul/features/money_view/envelopes.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/welcome/presentation/splash_screen.dart';
import 'package:simpul_api/simpul_api.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/money_fixtures.dart';
import '../support/pump_app.dart';

WalletView _wallet(
  String id,
  String name,
  int balance,
  int free,
  List<BudgetView> budgets,
) => WalletView(
  id: id,
  institutionCode: 'jago',
  institutionName: 'Jago',
  name: name,
  currency: 'IDR',
  budgeted: true,
  balanceMinor: balance,
  freeFundsMinor: free,
  budgets: budgets,
);

/// Two Budgets whose names differ only in case, and one of them in two
/// Wallets: the server tells them apart by id.
final _server = MoneyView(
  currency: 'IDR',
  freeFundsMinor: 400000,
  budgets: const [
    BudgetView(
      id: 'e1',
      name: 'Makan',
      remainingMinor: 700000,
      limitMinor: 1200000,
    ),
    BudgetView(
      id: 'e2',
      name: 'makan',
      remainingMinor: 250000,
      limitMinor: 500000,
    ),
  ],
  wallets: [
    _wallet('a1', 'Utama', 3250000, 400000, const [
      BudgetView(
        id: 'e1',
        name: 'Makan',
        remainingMinor: 600000,
        limitMinor: 1000000,
      ),
      BudgetView(
        id: 'e2',
        name: 'makan',
        remainingMinor: 250000,
        limitMinor: 500000,
      ),
    ]),
    _wallet('a2', 'Gaji', 2000000, 0, const [
      BudgetView(
        id: 'e1',
        name: 'Makan',
        remainingMinor: 100000,
        limitMinor: 200000,
      ),
    ]),
  ],
);

/// Through the real mapper: "Makan" (limit 1.000.000) has a cell in both
/// Pockets of one Wallet.
MoneyView _mapped() {
  List<AccountCell> cells(List<(String, int)> cells) => [
    for (final (envelope, balance) in cells)
      standardSerializers.deserializeWith(
        AccountCell.serializer,
        cellJson(envelope, balance),
      )!,
  ];
  return moneyViewOf(
    accounts: standardSerializers.deserializeWith(
      AccountList.serializer,
      accountListJson([
        accountJson(
          'w1',
          'Utama',
          balance: 950000,
          pockets: [
            accountJson('p1', 'Harian', parent: 'w1', balance: 450000),
            accountJson('p2', 'Belanja', parent: 'w1', balance: 500000),
          ],
        ),
      ]),
    )!,
    envelopes: standardSerializers.deserializeWith(
      EnvelopeList.serializer,
      envelopeListJson([
        envelopeJson('ff', 'Dana Bebas', system: true),
        envelopeJson('e1', 'Makan', limit: 1000000, total: 700000),
      ]),
    )!,
    cells: {
      'p1': cells([('ff', 150000), ('e1', 300000)]),
      'p2': cells([('ff', 100000), ('e1', 400000)]),
    },
  );
}

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

Future<FakeMoneyRepository> _signedIn(
  WidgetTester tester, [
  MoneyView? view,
]) async {
  final money = FakeMoneyRepository(view ?? _server);
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    money: money,
  );
  return money;
}

void main() {
  test('Budgets group by id, not by name', () {
    final envelopes = envelopesOf(_server);

    expect(envelopes.map((e) => e.key), ['e1', 'e2']);
    expect(envelopes.map((e) => e.name), ['Makan', 'makan']);
    expect(envelopes.first.remainingMinor, 700000);
    expect(envelopes.first.cells, hasLength(2));
  });

  testWidgets('Home and Wallet show what the server holds', (tester) async {
    final money = await _signedIn(tester);

    expect(money.loads, 1);
    expect(textIn(SemanticsIds.homeTotalText, 'Rp 5.250.000'), findsOneWidget);
    expect(find.text('Dana Bebas Rp 400.000'), findsOneWidget);

    await _tap(tester, SemanticsIds.navWalletTab);
    expect(byId('${SemanticsIds.walletCardItem}.a1'), findsOneWidget);
    expect(byId('${SemanticsIds.walletCardItem}.a2'), findsOneWidget);
  });

  testWidgets('a Budget opens by its id; no name in a route or an id', (
    tester,
  ) async {
    await _signedIn(tester);
    await _tap(tester, SemanticsIds.homeAllBudgetsButton);

    expect(byId('${SemanticsIds.budgetsItem}.Makan'), findsNothing);
    expect(byId('${SemanticsIds.budgetsItem}.makan'), findsNothing);
    await _tap(tester, '${SemanticsIds.budgetsItem}.e2');

    final router = _container(tester).read(routerProvider);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/budgets/e2');
    expect(find.text('Rp 250.000'), findsWidgets);
    expect(find.text('Rp 700.000'), findsNothing);

    router.go('/budgets/e1');
    await tester.pumpAndSettle();
    expect(find.text('Rp 700.000'), findsWidgets);
    expect(find.text('Jago · Gaji'), findsOneWidget);
  });

  testWidgets('the first load shows an indicator, then the data', (
    tester,
  ) async {
    final money = FakeMoneyRepository(_server)..gate = Completer();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository()..restored = fakeSession(),
          ),
          moneyRepositoryProvider.overrideWithValue(money),
        ],
        child: const SimpulApp(locale: Locale('id')),
      ),
    );
    // The splash intro plays out before the home screen appears.
    await pumpFrames(
      tester,
      splashDuration + const Duration(milliseconds: 500),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(byId(SemanticsIds.homeTotalText), findsNothing);

    money.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(textIn(SemanticsIds.homeTotalText, 'Rp 5.250.000'), findsOneWidget);
  });

  testWidgets('a failed first load offers a retry that reloads', (
    tester,
  ) async {
    final money = FakeMoneyRepository(_server)..error = Exception('offline');
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      money: money,
    );

    expect(
      find.text('Data wallet gagal dimuat. Periksa koneksi, lalu coba lagi.'),
      findsOneWidget,
    );
    expect(byId(SemanticsIds.homeTotalText), findsNothing);

    money.error = null;
    await _tap(tester, SemanticsIds.tabsLoadRetryButton);
    expect(money.loads, 2);
    expect(textIn(SemanticsIds.homeTotalText, 'Rp 5.250.000'), findsOneWidget);
  });

  testWidgets('a failed reload keeps the old data under a banner', (
    tester,
  ) async {
    final money = await _signedIn(tester);
    money.error = Exception('offline');
    _container(tester).invalidate(serverMoneyProvider);
    await tester.pumpAndSettle();

    expect(
      find.text('Gagal memperbarui. Angka di bawah mungkin belum terbaru.'),
      findsOneWidget,
    );
    expect(textIn(SemanticsIds.homeTotalText, 'Rp 5.250.000'), findsOneWidget);

    money
      ..error = null
      ..view = _server.copyWith(wallets: [_server.wallets.first]);
    await _tap(tester, SemanticsIds.tabsBannerRetryButton);
    expect(byId(SemanticsIds.tabsBannerRetryButton), findsNothing);
    expect(textIn(SemanticsIds.homeTotalText, 'Rp 3.250.000'), findsOneWidget);
  });

  testWidgets('a failed history is not an empty history', (tester) async {
    final money = FakeMoneyRepository(_server)
      ..historyError = Exception('offline');
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      money: money,
    );

    expect(
      find.text('Gagal memperbarui. Angka di bawah mungkin belum terbaru.'),
      findsOneWidget,
    );
    expect(textIn(SemanticsIds.homeTotalText, 'Rp 5.250.000'), findsOneWidget);

    money.historyError = null;
    await _tap(tester, SemanticsIds.tabsBannerRetryButton);
    expect(byId(SemanticsIds.tabsBannerRetryButton), findsNothing);
  });

  testWidgets('no accounts on the server is the empty Home', (tester) async {
    await _signedIn(tester, MoneyView.empty);

    expect(tester.takeException(), isNull);
    expect(textIn(SemanticsIds.homeTotalText, 'Rp 0'), findsOneWidget);
    expect(find.text('Belum ada transaksi.'), findsOneWidget);
  });

  testWidgets('another user gets their own data, never the last one', (
    tester,
  ) async {
    final money = await _signedIn(tester);
    money.view = MoneyView.empty;
    await _container(tester)
        .read(sessionControllerProvider.notifier)
        .signedIn(
          AuthSession(
            accessToken: 'b',
            user: fakeMe().rebuild((b) => b..id = 'other-user'),
          ),
        );
    await tester.pumpAndSettle();

    expect(money.loads, 2);
    expect(textIn(SemanticsIds.homeTotalText, 'Rp 0'), findsOneWidget);
  });

  testWidgets('a demo on sample data never calls the server', (tester) async {
    final money = FakeMoneyRepository(_server);
    await pumpApp(
      tester,
      FakeAuthRepository()
        ..restored = fakeSession(
          isDemo: true,
          isOnboarded: false,
          hasPassword: false,
        ),
      money: money,
    );
    await _tap(tester, SemanticsIds.demoStartNextButton);
    await _tap(tester, SemanticsIds.homeAllBudgetsButton);
    await _tap(tester, '${SemanticsIds.budgetsItem}.Makan');

    expect(find.text('Jago · Harian'), findsOneWidget);
    expect(money.loads, 0);
  });

  testWidgets('a Budget in two Pockets is one row on Home', (tester) async {
    await _signedIn(tester, _mapped());

    expect(find.text('Makan'), findsOneWidget);
    expect(find.text('Rp 700.000'), findsOneWidget);
    expect(find.text('tersisa dari Rp 1.000.000'), findsOneWidget);
    expect(find.text('tersisa dari Rp 0'), findsNothing);
  });

  testWidgets('a cell without the limit shows only what it holds', (
    tester,
  ) async {
    await _signedIn(tester, _mapped());
    await _tap(tester, SemanticsIds.navWalletTab);
    await _tap(tester, '${SemanticsIds.walletCardItem}.w1');

    expect(find.text('Rp 300.000'), findsOneWidget);
    expect(find.text('Rp 400.000'), findsOneWidget);
    expect(find.text('tersisa dari Rp 1.000.000'), findsOneWidget);
    expect(find.text('tersisa dari Rp 0'), findsNothing);
  });

  testWidgets('signing in again loads fresh, never the cached numbers', (
    tester,
  ) async {
    final auth = FakeAuthRepository()..restored = fakeSession();
    final money = FakeMoneyRepository(_server);
    await pumpApp(tester, auth, money: money);
    final session = _container(tester).read(sessionControllerProvider.notifier);
    await session.logout();
    await tester.pumpAndSettle();

    money
      ..view = MoneyView.empty
      ..gate = Completer();
    await session.signedIn(fakeSession());
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(money.loads, 2);
    expect(find.text('Rp 5.250.000'), findsNothing);

    money.gate!.complete();
    await tester.pumpAndSettle();
    expect(textIn(SemanticsIds.homeTotalText, 'Rp 0'), findsOneWidget);
  });

  testWidgets('a demo that restarts before setup is back at the choice', (
    tester,
  ) async {
    final money = FakeMoneyRepository(_server);
    await pumpApp(
      tester,
      FakeAuthRepository()
        ..restored = fakeSession(
          isDemo: true,
          isOnboarded: false,
          hasPassword: false,
        ),
      money: money,
    );

    final router = _container(tester).read(routerProvider);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/setup/start');
    expect(money.loads, 0);
  });
}
