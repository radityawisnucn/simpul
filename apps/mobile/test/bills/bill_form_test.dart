import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/range_calendar.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/bills/domain/bill.dart';
import 'package:simpul/features/bills/presentation/bills_controller.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../record/record_robot.dart' show isSelected;
import '../record/server_fixture.dart' show serverView;
import '../support/fake_auth_repository.dart';
import '../support/fake_bills_repository.dart';
import '../support/pump_app.dart';

Future<void> _tap(WidgetTester tester, String id) async {
  // A focused field keeps scrolling itself into view and moves the button.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

/// A server user on the new bill form, the clock fixed on 8 Dec 2026.
Future<void> _form(
  WidgetTester tester,
  FakeBillsRepository repo, {
  MoneyView view = serverView,
  bool demo = false,
}) async {
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(isDemo: demo),
    bills: repo,
    overrides: [
      moneyViewProvider.overrideWithValue(view),
      billsClockProvider.overrideWithValue(() => DateTime(2026, 12, 8)),
    ],
  );
  await openPath(tester, '/bills');
  await _tap(tester, SemanticsIds.billsAddButton);
}

String _wallet(String key) => '${SemanticsIds.billFormWalletItem}.$key';
String _budget(String key) => '${SemanticsIds.billFormBudgetItem}.$key';

/// The Wallet row drops its choices down.
Future<void> _pickWallet(WidgetTester tester, String key) async {
  await _tap(tester, SemanticsIds.billFormWalletButton);
  await _tap(tester, _wallet(key));
}

Future<void> _fillIn(WidgetTester tester) async {
  await enter(tester, SemanticsIds.billFormNameInput, 'Listrik');
  await enter(tester, SemanticsIds.billFormAmountInput, '320000');
}

void main() {
  testWidgets('a name fills in the rest until it is chosen by hand', (
    tester,
  ) async {
    final repo = FakeBillsRepository();
    await _form(tester, repo);
    String kind(String k) => '${SemanticsIds.billFormKindItem}.$k';
    await enter(tester, SemanticsIds.billFormNameInput, 'Gaji');
    await tester.pumpAndSettle();
    expect(isSelected(tester, kind('income')), isTrue);
    await enter(tester, SemanticsIds.billFormNameInput, 'net');
    await tester.pumpAndSettle();
    expect(isSelected(tester, kind('expense')), isTrue);
    await _tap(tester, '${SemanticsIds.billFormSuggestItem}.netflix');
    expect(find.text('Dikenali: Langganan · Video'), findsOneWidget);
    await enter(tester, SemanticsIds.billFormNameInput, 'Pajak mobil');
    await enter(tester, SemanticsIds.billFormAmountInput, '2500000');
    await _pickWallet(tester, 'a1');
    await _tap(tester, SemanticsIds.billFormSaveButton);
    expect(repo.created!.cycle, BillCycle.yearly);
    expect(repo.created!.kind, BillKind.expense);
  });

  testWidgets('only a Pocket or a Wallet without Pockets is offered', (
    tester,
  ) async {
    await _form(tester, FakeBillsRepository());
    await _tap(tester, SemanticsIds.billFormWalletButton);

    expect(byId(_wallet('a1')), findsOneWidget);
    expect(byId(_wallet('p1')), findsOneWidget);
    expect(byId(_wallet('p2')), findsOneWidget);
    expect(byId(_wallet('t1')), findsOneWidget);
    expect(byId(_wallet('w2')), findsNothing, reason: 'it has Pockets');
  });

  testWidgets('save sends the item once with the account and the Budget', (
    tester,
  ) async {
    final repo = FakeBillsRepository();
    await _form(tester, repo);
    await _fillIn(tester);
    await _pickWallet(tester, 'a1');
    await _tap(tester, _budget('e1'));
    await _tap(tester, SemanticsIds.billFormSaveButton);

    final sent = repo.created!;
    expect(repo.createCalls, 1);
    expect(sent.kind, BillKind.expense);
    expect(sent.name, 'Listrik');
    expect(sent.amountMinor, 320000);
    expect(sent.accountId, 'a1');
    expect(sent.budgetId, 'e1');
    expect(sent.cycle, BillCycle.monthly);
    expect(sent.anchorDate, DateTime(2026, 12, 8));
    expect(
      byId(SemanticsIds.billFormSaveButton),
      findsNothing,
      reason: 'closed',
    );
  });

  testWidgets('a bill saved from the entry form closes that form too', (
    tester,
  ) async {
    final repo = FakeBillsRepository();
    await _form(tester, repo);
    await openPath(tester, '/home');
    for (final save in [false, true]) {
      await _tap(tester, SemanticsIds.navAddButton);
      await _tap(tester, SemanticsIds.addMenuManualItem);
      await _tap(tester, SemanticsIds.addKindButton);
      await _tap(tester, '${SemanticsIds.addKindItem}.bill');
      if (save) {
        await _fillIn(tester);
        await _tap(tester, SemanticsIds.billFormSaveButton);
        expect(repo.createCalls, 1);
        expect(find.byType(BottomSheet), findsNothing);
      } else {
        // Without saving, the arrow goes back to the entry.
        await _tap(tester, SemanticsIds.billFormBackButton);
        expect(byId(SemanticsIds.addSaveButton), findsOneWidget);
        await _tap(tester, SemanticsIds.addBackButton);
      }
    }
  });

  testWidgets('a Budget goes with an expense on a budgeted account only', (
    tester,
  ) async {
    await _form(tester, FakeBillsRepository());
    await _pickWallet(tester, 'a1');
    expect(byId(_budget('e1')), findsOneWidget);

    await _pickWallet(tester, 't1');
    expect(byId(_budget('e1')), findsNothing, reason: 'a tracking account');

    await _pickWallet(tester, 'a1');
    await _tap(tester, '${SemanticsIds.billFormKindItem}.income');
    // Its place is kept, empty.
    expect(byId(_budget('e1')).hitTestable(), findsNothing, reason: 'income');
  });

  testWidgets('the amount follows the currency of the account', (tester) async {
    const usd = WalletView(
      id: 'usd1',
      institutionCode: 'wise',
      institutionName: 'Wise',
      name: 'USD',
      currency: 'USD',
      budgeted: false,
      balanceMinor: 0,
      freeFundsMinor: 0,
    );
    final repo = FakeBillsRepository();
    await _form(
      tester,
      repo,
      view: serverView.copyWith(wallets: [...serverView.wallets, usd]),
    );
    await _pickWallet(tester, 'usd1');
    await enter(tester, SemanticsIds.billFormNameInput, 'Netflix');
    await enter(tester, SemanticsIds.billFormAmountInput, '3.5');
    await _tap(tester, SemanticsIds.billFormSaveButton);

    expect(repo.created!.amountMinor, 350);
    expect(repo.created!.currency, 'USD');
  });

  testWidgets('the limit message shows and the form stays', (tester) async {
    final repo = FakeBillsRepository()
      ..writeError = problemError(409, 'LIMIT_REACHED');
    await _form(tester, repo);
    await _fillIn(tester);
    await _tap(tester, SemanticsIds.billFormSaveButton);

    expect(
      find.text(
        'Batas 50 tagihan tercapai, yang dijeda ikut dihitung. Hapus yang tidak dipakai, lalu coba lagi.',
      ),
      findsOneWidget,
    );
    expect(byId(SemanticsIds.billFormSaveButton), findsOneWidget);
  });

  testWidgets('a rate limit on save says how long to wait', (tester) async {
    final repo = FakeBillsRepository()
      ..writeError = problemError(429, 'RATE_LIMITED', retryAfter: '30');
    await _form(tester, repo);
    await _fillIn(tester);
    await _tap(tester, SemanticsIds.billFormSaveButton);

    expect(
      find.text('Terlalu banyak percobaan. Coba lagi dalam 30 detik.'),
      findsOneWidget,
    );
  });

  testWidgets('a demo user is told the limit is 25', (tester) async {
    final repo = FakeBillsRepository()
      ..writeError = problemError(409, 'LIMIT_REACHED');
    await _form(tester, repo, demo: true);
    await _fillIn(tester);
    await _tap(tester, SemanticsIds.billFormSaveButton);

    expect(find.textContaining('Batas 25 tagihan'), findsOneWidget);
  });

  testWidgets('a double tap creates one item', (tester) async {
    final repo = FakeBillsRepository()..createGate = Completer();
    await _form(tester, repo);
    await _fillIn(tester);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(byId(SemanticsIds.billFormSaveButton));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.billFormSaveButton));
    await tester.pump();
    await tester.tap(byId(SemanticsIds.billFormSaveButton));
    await tester.pump();

    repo.createGate!.complete();
    await tester.pumpAndSettle();
    expect(repo.createCalls, 1);
  });

  testWidgets('without any account the form says so and cannot save', (
    tester,
  ) async {
    final repo = FakeBillsRepository();
    await _form(tester, repo, view: MoneyView.empty);
    await _fillIn(tester);
    await _tap(tester, SemanticsIds.billFormSaveButton);

    expect(find.text('Tambah Wallet dulu, lalu buat tagihan.'), findsOneWidget);
    expect(repo.createCalls, 0);
  });

  testWidgets('switching to income moves nothing and keeps the sheet as tall', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _form(tester, FakeBillsRepository());
    await _pickWallet(tester, 'a1');
    double top(String id) => tester.getTopLeft(byId(id)).dy;
    Rect save() => tester.getRect(byId(SemanticsIds.billFormSaveButton));
    final foot = save();
    final before = (
      top(SemanticsIds.billFormBackButton),
      top(SemanticsIds.billFormNameInput),
      top(SemanticsIds.billFormStartButton),
    );
    await _tap(tester, '${SemanticsIds.billFormKindItem}.income');

    expect((
      top(SemanticsIds.billFormBackButton),
      top(SemanticsIds.billFormNameInput),
      top(SemanticsIds.billFormStartButton),
    ), before);
    expect(save(), foot);
  });

  /// Eight Budgets, of which the account holds only "e1".
  MoneyView many([List<String> more = const []]) => serverView.copyWith(
    budgets: [
      ...serverView.budgets,
      for (final name in ['b2', 'b3', 'b4', 'b5', 'b6', 'b7', 'b8', ...more])
        BudgetView(id: name, name: name, remainingMinor: 0, limitMinor: 100),
    ],
  );

  testWidgets('every Budget is offered, a few first', (tester) async {
    final repo = FakeBillsRepository();
    await _form(tester, repo, view: many());
    await _fillIn(tester);
    await _pickWallet(tester, 'a1');
    expect(byId(_budget('b8')), findsNothing);

    await _tap(tester, SemanticsIds.billFormAllBudgetsButton);
    await _tap(tester, _budget('b8'));
    // Folded again, the one picked stays in sight.
    await _tap(tester, SemanticsIds.billFormAllBudgetsButton);
    expect(byId(_budget('b8')), findsOneWidget);
    expect(byId(_budget('b7')), findsNothing);
    await _tap(tester, SemanticsIds.billFormSaveButton);
    expect(repo.created!.budgetId, 'b8');
  });

  testWidgets('a Budget added from the form is picked in it', (tester) async {
    final repo = FakeBillsRepository();
    final shown = NotifierProvider<_Shown, MoneyView>(() => _Shown(many()));
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      bills: repo,
      overrides: [
        moneyViewProvider.overrideWith((ref) => ref.watch(shown)),
        billsClockProvider.overrideWithValue(() => DateTime(2026, 12, 8)),
      ],
    );
    await openPath(tester, '/bills');
    await _tap(tester, SemanticsIds.billsAddButton);
    await _fillIn(tester);
    await _pickWallet(tester, 'a1');
    await _tap(tester, SemanticsIds.billFormAddBudgetButton);
    await enter(tester, SemanticsIds.budgetFormNameInput, 'baru');
    await enter(tester, SemanticsIds.budgetFormLimitInput, '100000');
    await _tap(tester, SemanticsIds.budgetFormSaveButton);
    // What the reload after it brings.
    ProviderScope.containerOf(
      tester.element(byId(SemanticsIds.billFormNameInput)),
    ).read(shown.notifier).set(many(['baru']));
    await tester.pumpAndSettle();
    await _tap(tester, SemanticsIds.billFormSaveButton);
    expect(repo.created!.name, 'Listrik');
    expect(repo.created!.budgetId, 'baru');
  });

  testWidgets('the cycle is one row and the due day a calendar in the sheet', (
    tester,
  ) async {
    final repo = FakeBillsRepository();
    await _form(tester, repo);
    await _fillIn(tester);
    expect(find.textContaining('Ditagih tiap'), findsNothing);
    expect(byId('${SemanticsIds.billFormCycleItem}.weekly'), findsNothing);
    await _tap(tester, SemanticsIds.billFormCycleButton);
    await _tap(tester, '${SemanticsIds.billFormCycleItem}.weekly');
    await _tap(tester, SemanticsIds.billFormStartButton);
    await _tap(tester, '${SemanticsIds.billFormDayItem}.2026-12-20');
    await _tap(tester, SemanticsIds.billFormSaveButton);
    expect(repo.created!.cycle, BillCycle.weekly);
    expect(repo.created!.anchorDate, DateTime(2026, 12, 20));
  });

  for (final path in ['/bills/new', '/bills/b1/edit']) {
    testWidgets('$path fills the screen and only its fields move', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _form(
        tester,
        FakeBillsRepository(
          bills: [
            Bill(
              id: 'b1',
              name: 'Kos',
              kind: BillKind.expense,
              amountMinor: 1750000,
              cycle: BillCycle.monthly,
              nextDue: DateTime(2027),
              accountId: 'a1',
              budgetId: 'e1',
            ),
          ],
        ),
        view: many(),
      );
      await _tap(tester, SemanticsIds.billFormBackButton);
      await openPath(tester, path);
      final around = [
        SemanticsIds.billFormBackButton,
        SemanticsIds.billFormSaveButton,
      ];
      List<Rect> rects() => [
        tester.getRect(find.byType(BottomSheet)),
        for (final id in around) tester.getRect(byId(id)),
      ];
      final before = rects();
      expect(before.first, const Rect.fromLTRB(0, 0, 390, 844));

      await _tap(tester, SemanticsIds.billFormStartButton);
      expect(rects(), before);
      // The whole calendar is in sight without scrolling to it.
      final calendar = tester.getRect(find.byType(DayCalendar));
      expect(calendar.top, greaterThanOrEqualTo(before[1].bottom));
      expect(calendar.bottom, lessThanOrEqualTo(844));
      await _tap(tester, SemanticsIds.billFormStartButton);
      expect(rects(), before);
    });
  }

  testWidgets('an income says where the money goes instead of a Budget', (
    tester,
  ) async {
    await _form(tester, FakeBillsRepository());
    await _pickWallet(tester, 'a1');
    expect(find.textContaining('Masuk ke Dana Bebas'), findsNothing);
    await _tap(tester, '${SemanticsIds.billFormKindItem}.income');
    expect(find.textContaining('Masuk ke Dana Bebas'), findsOneWidget);
  });

  testWidgets('one pill opens at a time, under the row', (tester) async {
    await _form(tester, FakeBillsRepository());
    await _tap(tester, SemanticsIds.billFormCycleButton);
    expect(byId('${SemanticsIds.billFormCycleItem}.yearly'), findsOneWidget);
    await _tap(tester, SemanticsIds.billFormWalletButton);
    expect(byId('${SemanticsIds.billFormCycleItem}.yearly'), findsNothing);
    expect(byId(_wallet('a1')), findsOneWidget);
    await _tap(tester, SemanticsIds.billFormWalletButton);
    expect(byId(_wallet('a1')), findsNothing);
  });

  testWidgets('a note goes along', (tester) async {
    final repo = FakeBillsRepository();
    await _form(tester, repo);
    await _fillIn(tester);
    await _pickWallet(tester, 'a1');
    await _tap(tester, SemanticsIds.billFormNoteButton);
    await enter(tester, SemanticsIds.billFormNoteInput, ' ID 5123 ');
    await _tap(tester, SemanticsIds.billFormSaveButton);
    expect(repo.created!.note, 'ID 5123');
  });

  testWidgets('the form fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await _form(tester, FakeBillsRepository(), view: many());
    await _pickWallet(tester, 'a1');
    await _tap(tester, SemanticsIds.billFormAllBudgetsButton);
    await _tap(tester, SemanticsIds.billFormStartButton);
    expect(tester.takeException(), isNull);
  });
}

class _Shown extends Notifier<MoneyView> {
  _Shown(this._first);

  final MoneyView _first;

  @override
  MoneyView build() => _first;

  void set(MoneyView view) => state = view;
}
