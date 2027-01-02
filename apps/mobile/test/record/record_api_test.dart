import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/presentation/session_controller.dart';
import 'package:simpul/features/activity/presentation/session_transactions.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/record/presentation/accounts.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';
import 'record_robot.dart';
import 'server_fixture.dart';

final _timeout = DioException.connectionTimeout(
  timeout: const Duration(seconds: 1),
  requestOptions: RequestOptions(path: '/journals/expense'),
);

/// What the server's history answers once an expense of [amount] is in.
List<ActivityRecord> _spent(ActivitySide from, int amount) => [
  ActivityRecord(
    kind: ActivityKind.expense,
    from: from,
    amountMinor: amount,
    currency: 'IDR',
    occurredAt: DateTime.now(),
  ),
];

void main() {
  for (final path in ['/add', '/transfer']) {
    testWidgets('without a Wallet $path leads to adding one', (tester) async {
      await signedIn(tester, view: serverView.copyWith(wallets: const []));
      await openPath(tester, path);
      await tapId(tester, SemanticsIds.addWalletButton);
      expect(byId(SemanticsIds.setupInstitutionSearchInput), findsOneWidget);
    });
  }

  testWidgets('an expense posts once with the Budget id and minor units', (
    tester,
  ) async {
    stillMotion(tester);
    final (money, container) = await signedIn(tester);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');
    await type(tester, '25 000');
    money.view = money.view.copyWith(
      activity: _spent((
        place: (walletId: 'a1', pocket: null, budget: 'e1'),
        account: 'Jago · Utama',
        budget: 'Makan',
        budgeted: true,
      ), 25000),
    );
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.calls, hasLength(1));
    expect(money.calls.single.method, 'expense');
    expect(money.calls.single.args, {
      'accountId': 'a1',
      'budgetId': 'e1',
      'amountMinor': 25000,
      'note': null,
    });
    expect(money.loads, 2, reason: 'the server view reloads');
    expect(container.read(journalProvider), isEmpty);
    expect(
      textIn(SemanticsIds.messageCard, 'Rp 25.000 · Jago · Utama'),
      findsOneWidget,
    );

    await tapId(tester, SemanticsIds.navActivityTab);
    expect(find.text('Jago · Utama · Makan'), findsOneWidget);
    expect(find.text('-Rp 25.000'), findsWidgets);
  });

  testWidgets('a Budget with no cell on the account can take an expense', (
    tester,
  ) async {
    const hiburan = BudgetView(
      id: 'e2',
      name: 'Hiburan',
      remainingMinor: 0,
      limitMinor: 0,
    );
    final (money, _) = await signedIn(
      tester,
      view: serverView.copyWith(budgets: [...serverView.budgets, hiburan]),
    );
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await tapId(tester, SemanticsIds.addBudgetButton);

    expect(
      textIn('${SemanticsIds.addBudgetOption}.e2', 'Hiburan'),
      findsOneWidget,
    );
    expect(find.text('Rp 0'), findsWidgets);

    await tapId(tester, '${SemanticsIds.addBudgetOption}.e2');
    await type(tester, '5 000');
    expect(
      find.text('Hiburan akan lewat Rp 5.000. Tetap bisa disimpan.'),
      findsOneWidget,
    );
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.calls.single.args['budgetId'], 'e2');
  });

  testWidgets('only a budgeted account offers Budgets it holds no cell of', (
    tester,
  ) async {
    const hiburan = BudgetView(
      id: 'e2',
      name: 'Hiburan',
      remainingMinor: 0,
      limitMinor: 0,
    );
    final view = fxServerView.copyWith(
      budgets: [...serverView.budgets, hiburan],
    );
    final accounts = accountsOf(view);
    List<String> offered(String id) => [
      for (final b in budgetsOn(
        view,
        accounts.firstWhere((a) => a.walletId == id),
      ))
        b.key,
    ];

    expect(offered('a1'), ['e1', 'e2']);
    expect(offered('t1'), isEmpty, reason: 'tracking account');
    expect(offered('usd1'), isEmpty, reason: 'foreign currency, tracking');
  });

  testWidgets('a Pocket is the account the server gets', (tester) async {
    final (money, _) = await signedIn(tester);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await tapId(tester, SemanticsIds.addAccountButton);
    await tapId(tester, '${SemanticsIds.addAccountOption}.w2.p1');
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.calls.single.args['accountId'], 'p1');
    expect(money.calls.single.args['budgetId'], isNull);
  });

  testWidgets('a double tap sends one request', (tester) async {
    final (money, _) = await signedIn(tester);
    money.journalGate = Completer();
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await type(tester, '5 000');
    await tapNow(tester, SemanticsIds.addSaveButton);
    await tapNow(tester, SemanticsIds.addSaveButton);
    expect(canPress(tester, SemanticsIds.addSaveButton), isFalse);

    money.journalGate!.complete();
    await tester.pumpAndSettle();
    expect(money.calls, hasLength(1));
  });

  testWidgets('a retry after a failure keeps the key', (tester) async {
    final (money, _) = await signedIn(tester);
    money.journalError = _timeout;
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(errorText(tester), 'Gagal terhubung ke server. Coba lagi.');
    expect(canPress(tester, SemanticsIds.addSaveButton), isTrue);

    money.journalError = null;
    await tapId(tester, SemanticsIds.addSaveButton);
    expect(money.calls, hasLength(2));
    expect(money.calls[1].key, money.calls[0].key);
    expect(money.calls[1].at, money.calls[0].at);
  });

  testWidgets('a changed amount gets a new key', (tester) async {
    final (money, _) = await signedIn(tester);
    money.journalError = _timeout;
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);
    await type(tester, '0');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.calls, hasLength(2));
    expect(money.calls[1].key, isNot(money.calls[0].key));
    expect(money.calls[1].args['amountMinor'], 50000);
    expect(money.calls[1].at, isNot(money.calls[0].at));
  });

  Future<FakeMoneyRepository> failOnce(WidgetTester tester) async {
    final (money, _) = await signedIn(tester);
    money.journalError = _timeout;
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);
    return money;
  }

  testWidgets('a changed note gets a new key', (tester) async {
    final money = await failOnce(tester);
    await enter(tester, SemanticsIds.addNoteInput, 'Kopi');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.calls[1].key, isNot(money.calls[0].key));
  });

  testWidgets('a changed account gets a new key', (tester) async {
    final money = await failOnce(tester);
    await tapId(tester, SemanticsIds.addAccountButton);
    await tapId(tester, '${SemanticsIds.addAccountOption}.w2.p2');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.calls[1].args['accountId'], 'p2');
    expect(money.calls[1].key, isNot(money.calls[0].key));
  });

  testWidgets('a changed Budget gets a new key', (tester) async {
    final money = await failOnce(tester);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.calls[1].args['budgetId'], 'e1');
    expect(money.calls[1].key, isNot(money.calls[0].key));
  });

  testWidgets('an archived Budget reloads and the message stays', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');
    await type(tester, '5 000');
    // The reload no longer has the Budget, so the picked place changes.
    final [a1, ...rest] = serverView.wallets;
    money
      ..journalError = problemError(409, 'ARCHIVED')
      ..view = serverView.copyWith(
        budgets: const [],
        wallets: [
          a1.copyWith(
            balanceMinor: a1.balanceMinor,
            freeFundsMinor: a1.freeFundsMinor,
            pockets: a1.pockets,
            budgets: const [],
          ),
          ...rest,
        ],
      );
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.loads, 2);
    expect(textIn(SemanticsIds.addBudgetButton, 'Dana Bebas'), findsOneWidget);
    expect(
      errorText(tester),
      'Wallet atau Budget ini sudah diarsipkan. Pilih yang lain.',
    );
  });

  testWidgets('a tracking Wallet expense is titled with the Wallet', (
    tester,
  ) async {
    stillMotion(tester);
    final (money, _) = await signedIn(tester);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await tapId(tester, SemanticsIds.addAccountButton);
    await tapId(tester, '${SemanticsIds.addAccountOption}.t1');
    await type(tester, '5 000');
    money.view = money.view.copyWith(
      activity: _spent((
        place: (walletId: 't1', pocket: null, budget: null),
        account: 'Tunai · Dompet',
        budget: null,
        budgeted: false,
      ), 5000),
    );
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.calls.single.args['accountId'], 't1');
    expect(textIn(SemanticsIds.messageCard, 'Rp 5.000'), findsOneWidget);
    await tester.pump(const Duration(seconds: 8));
    await tapId(tester, SemanticsIds.navActivityTab);
    await pickId(
      tester,
      SemanticsIds.activityAccountButton,
      '${SemanticsIds.activityAccountItem}.t1',
    );
    // The filter, and the row's title and detail.
    expect(find.text('Tunai · Dompet'), findsNWidgets(3));
    expect(find.text('Dana Bebas'), findsNothing);
  });

  testWidgets('a reply after sign-out records nothing', (tester) async {
    final (money, container) = await signedIn(tester);
    money.journalGate = Completer();
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await type(tester, '5 000');
    await tapNow(tester, SemanticsIds.addSaveButton);
    await container.read(sessionControllerProvider.notifier).logout();
    await tester.pump();

    money.journalGate!.complete();
    await tester.pumpAndSettle();
    expect(money.calls, hasLength(1));
    expect(container.read(sessionActivityProvider), isEmpty);
  });

  testWidgets('an unexpected error brings the button back', (tester) async {
    final (money, _) = await signedIn(tester);
    money.journalError = StateError('boom');
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(errorText(tester), 'Gagal terhubung ke server. Coba lagi.');
    expect(canPress(tester, SemanticsIds.addSaveButton), isTrue);
  });

  testWidgets('problem codes become messages', (tester) async {
    final (money, _) = await signedIn(tester);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await type(tester, '5 000');
    for (final (code, text) in [
      (
        'INSUFFICIENT_FUNDS',
        'Saldo Wallet tidak cukup. Kecilkan nominal, lalu coba lagi.',
      ),
      ('ARCHIVED', 'Wallet atau Budget ini sudah diarsipkan. Pilih yang lain.'),
      (
        'ACCOUNT_HAS_POCKETS',
        'Wallet ini punya Pocket. Pilih salah satu Pocket-nya.',
      ),
      ('NOT_FOUND', 'Wallet atau Budget ini sudah tidak ada. Pilih yang lain.'),
      (
        'VALIDATION_FAILED',
        'Ada isian yang tidak valid. Periksa, lalu coba lagi.',
      ),
    ]) {
      money.journalError = problemError(409, code);
      await tapId(tester, SemanticsIds.addSaveButton);
      expect(errorText(tester), text, reason: code);
    }
  });

  testWidgets('a rate limit says how long to wait', (tester) async {
    final (money, _) = await signedIn(tester);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await type(tester, '5 000');
    money.journalError = problemError(429, 'RATE_LIMITED', retryAfter: '45');
    await tapId(tester, SemanticsIds.addSaveButton);
    expect(
      errorText(tester),
      'Terlalu banyak percobaan. Coba lagi dalam 45 detik.',
    );
  });

  testWidgets('an overspent Budget shows the notice', (tester) async {
    stillMotion(tester);
    final (money, _) = await signedIn(tester);
    money.overspent = true;
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');
    await type(tester, '350 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(find.text('Makan di bawah nol'), findsOneWidget);
    expect(find.text('Makan Rp 350.000 disimpan'), findsOneWidget);
  });

  testWidgets('income sends the account and the amount', (tester) async {
    final (money, _) = await signedIn(tester);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await tapId(tester, SemanticsIds.addKindButton);
    await tapId(tester, '${SemanticsIds.addKindItem}.income');
    await type(tester, '100 000');
    await enter(tester, SemanticsIds.addNoteInput, 'Gaji');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.calls.single.method, 'income');
    expect(money.calls.single.args, {
      'accountId': 'a1',
      'amountMinor': 100000,
      'note': 'Gaji',
    });
  });

  testWidgets(
    'Home shows Spent and Income of the server, not of this session',
    (tester) async {
      final (money, _) = await signedIn(tester);
      money.view = serverView.copyWith(spentMinor: 200000, incomeMinor: 800000);
      await tapId(tester, SemanticsIds.navAddButton);
      await tapId(tester, SemanticsIds.addMenuManualItem);
      await tapId(tester, SemanticsIds.addKindButton);
      await tapId(tester, '${SemanticsIds.addKindItem}.income');
      await type(tester, '100 000');
      await tapId(tester, SemanticsIds.addSaveButton);
      await tapId(tester, SemanticsIds.navHomeTab);

      expect(find.text('Rp 800.000'), findsOneWidget);
      expect(find.text('Rp 200.000'), findsOneWidget);
      expect(find.text('25%'), findsOneWidget, reason: 'spent of income');
    },
  );

  testWidgets('a saved income offers Alokasikan on that account', (
    tester,
  ) async {
    await signedIn(tester);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await tapId(tester, SemanticsIds.addKindButton);
    await tapId(tester, '${SemanticsIds.addKindItem}.income');
    await type(tester, '100 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    await tester.tap(byId(SemanticsIds.savedNextButton));
    await tester.pumpAndSettle();

    expect(find.text('Bagikan pemasukan'), findsOneWidget);
    expect(find.textContaining('Jago · Utama'), findsWidgets);
  });

  testWidgets('a saved expense offers no Alokasikan', (tester) async {
    await signedIn(tester);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(byId(SemanticsIds.savedNextButton), findsNothing);
  });

  testWidgets('sample mode posts nothing to the API', (tester) async {
    final (money, container) = await signedIn(
      tester,
      before: (c) => c.read(sampleDataProvider.notifier).use(),
    );
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.calls, isEmpty);
    expect(container.read(journalProvider), hasLength(1));
  });

  test('an FX transfer row names both accounts and both amounts', () {
    final record = ActivityRecord(
      kind: ActivityKind.transferCurrencies,
      from: (
        place: (walletId: 'a1', pocket: null, budget: null),
        account: 'Jago · Utama',
        budget: null,
        budgeted: true,
      ),
      to: (
        place: (walletId: 'usd1', pocket: null, budget: null),
        account: 'Wise · Dolar',
        budget: null,
        budgeted: false,
      ),
      amountMinor: 81250,
      currency: 'IDR',
      amountInMinor: 500,
      currencyIn: 'USD',
      occurredAt: DateTime.now(),
    );
    final id = sessionTransactions([
      record,
    ], lookupAppLocalizations(const Locale('id'))).single;
    final en = sessionTransactions([
      record,
    ], lookupAppLocalizations(const Locale('en'))).single;

    expect(id.title, 'Jago · Utama ke Wise · Dolar');
    expect(id.detail, 'Rp 81.250 jadi US\$5,00');
    expect(en.detail, 'Rp81,250 to \$5.00');
    expect((id.amountMinor, id.currency, id.transfer), (81250, 'IDR', true));
  });

  test('session activity is labelled in the language shown', () {
    final records = [
      ActivityRecord(
        kind: ActivityKind.expense,
        from: (
          place: (walletId: 'a1', pocket: null, budget: null),
          account: 'Jago · Utama',
          budget: null,
          budgeted: true,
        ),
        amountMinor: 5000,
        currency: 'IDR',
        occurredAt: DateTime.now(),
      ),
    ];
    final id = sessionTransactions(
      records,
      lookupAppLocalizations(const Locale('id')),
    ).single;
    final en = sessionTransactions(
      records,
      lookupAppLocalizations(const Locale('en')),
    ).single;

    expect((id.title, id.detail), ('Dana Bebas', 'Jago · Utama · Dana Bebas'));
    expect((en.title, en.detail), ('Free Funds', 'Jago · Utama · Free Funds'));
    expect(en.amountMinor, -5000);
  });
}
