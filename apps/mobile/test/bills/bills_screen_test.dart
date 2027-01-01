import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/presentation/session_controller.dart';
import 'package:simpul/features/bills/presentation/bills_controller.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import 'package:simpul/features/bills/domain/bill.dart';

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

/// The items of mockup S46, due around 8 Dec 2026, with one paid already.
FakeBillsRepository _sample() {
  Bill bill(
    String id,
    String name,
    int amount,
    int days, {
    BillKind kind = BillKind.expense,
  }) => Bill(
    id: id,
    name: name,
    kind: kind,
    amountMinor: amount,
    cycle: BillCycle.monthly,
    nextDue: DateTime(2026, 12, 8 + days),
    monthlyEquivalentMinor: amount,
  );
  final insurance = bill('bpjs', 'BPJS', 150000, 33);
  return FakeBillsRepository(
    bills: [
      bill('internet', 'Internet', 350000, -3),
      bill('listrik', 'Listrik', 320000, 1),
      bill('streaming', 'Streaming', 69000, 10),
      insurance,
      bill('gaji', 'Gaji', 7500000, 17, kind: BillKind.income),
    ],
  )..paid = [(bill: insurance, amountMinor: 150000, on: DateTime(2026, 12, 8))];
}

/// Signed in, on the Bills screen, with the clock fixed on 8 Dec 2026.
Future<ProviderContainer> _bills(
  WidgetTester tester, {
  bool sample = true,
}) async {
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    bills: sample ? _sample() : null,
    overrides: [
      moneyViewProvider.overrideWithValue(sampleMoneyView),
      billsClockProvider.overrideWithValue(() => DateTime(2026, 12, 8)),
    ],
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  await tester.pumpAndSettle();
  await openPath(tester, '/bills');
  return container;
}

String _row(String id) => '${SemanticsIds.billsItem}.$id';

void main() {
  testWidgets('the month shows what is left, paid, later and income', (
    tester,
  ) async {
    await _bills(tester);

    expect(find.text('Belum dibayar'), findsOneWidget);
    expect(byId('${SemanticsIds.billsPaidItem}.bpjs'), findsOneWidget);
    expect(find.text('Nanti'), findsOneWidget);
    expect(find.text('Pemasukan rutin'), findsOneWidget);
    expect(textIn(_row('internet'), '3 hari lewat'), findsOneWidget);
    expect(textIn(_row('listrik'), 'Besok'), findsOneWidget);
    expect(textIn(SemanticsIds.billsUnpaidText, 'Rp 739.000'), findsOneWidget);
    expect(textIn(SemanticsIds.billsPaidText, 'Rp 150.000'), findsOneWidget);
    expect(find.text('dari Rp 889.000 · 16% lunas'), findsOneWidget);
  });

  testWidgets('marking a bill paid moves it one cycle on and counts it', (
    tester,
  ) async {
    await _bills(tester);

    await _tap(tester, _row('listrik'));
    await _tap(tester, SemanticsIds.billsCardPayButton);
    expect(byId(SemanticsIds.billsPayAmountInput), findsOneWidget);
    await _tap(tester, SemanticsIds.billsPaySaveButton);

    expect(textIn(SemanticsIds.billsUnpaidText, 'Rp 419.000'), findsOneWidget);
    expect(textIn(SemanticsIds.billsPaidText, 'Rp 470.000'), findsOneWidget);
    // Still listed as paid this month, and due again in the next.
    expect(byId('${SemanticsIds.billsPaidItem}.listrik'), findsOneWidget);
    expect(
      find.descendant(of: byId(_row('listrik')), matching: find.text('9 Jan')),
      findsOneWidget,
    );
  });

  testWidgets('a paid amount can be edited before saving', (tester) async {
    await _bills(tester);

    await _tap(tester, _row('listrik'));
    await _tap(tester, SemanticsIds.billsCardPayButton);
    await enter(tester, SemanticsIds.billsPayAmountInput, '300000');
    await _tap(tester, SemanticsIds.billsPaySaveButton);

    expect(textIn(SemanticsIds.billsPaidText, 'Rp 450.000'), findsOneWidget);
  });

  testWidgets('a user without sample data starts empty and can add a bill', (
    tester,
  ) async {
    final container = await _bills(tester, sample: false);

    expect(byId(SemanticsIds.billsEmptyText), findsOneWidget);
    await _tap(tester, SemanticsIds.billsAddButton);

    await _tap(tester, SemanticsIds.billFormSaveButton);
    expect(byId(SemanticsIds.billFormErrorText), findsOneWidget);
    expect(
      container
          .read(billsProvider(container.read(sessionUserProvider)))
          .value!
          .bills,
      isEmpty,
    );

    await enter(tester, SemanticsIds.billFormNameInput, 'Listrik');
    await enter(tester, SemanticsIds.billFormAmountInput, '320000');
    await _tap(tester, SemanticsIds.billFormSaveButton);

    final bills = container
        .read(billsProvider(container.read(sessionUserProvider)))
        .value!
        .bills;
    expect(bills.single.name, 'Listrik');
    expect(bills.single.amountMinor, 320000);
    expect(find.text('Listrik'), findsOneWidget);
  });

  testWidgets('an amount of zero is refused', (tester) async {
    final container = await _bills(tester, sample: false);
    await _tap(tester, SemanticsIds.billsAddButton);

    await enter(tester, SemanticsIds.billFormNameInput, 'Air');
    await enter(tester, SemanticsIds.billFormAmountInput, '0');
    await _tap(tester, SemanticsIds.billFormSaveButton);

    expect(byId(SemanticsIds.billFormErrorText), findsOneWidget);
    expect(
      container
          .read(billsProvider(container.read(sessionUserProvider)))
          .value!
          .bills,
      isEmpty,
    );
  });

  testWidgets('only an expense can name a Budget', (tester) async {
    await _bills(tester, sample: false);
    await _tap(tester, SemanticsIds.billsAddButton);
    await _tap(tester, SemanticsIds.billFormWalletButton);
    await _tap(tester, '${SemanticsIds.billFormWalletItem}.Harian');

    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            (w.properties.identifier ?? '').startsWith(
              SemanticsIds.billFormBudgetItem,
            ),
      ),
      findsWidgets,
    );

    await _tap(tester, '${SemanticsIds.billFormKindItem}.income');
    expect(
      find
          .byWidgetPredicate(
            (w) =>
                w is Semantics &&
                (w.properties.identifier ?? '').startsWith(
                  SemanticsIds.billFormBudgetItem,
                ),
          )
          .hitTestable(),
      findsNothing,
    );
  });
}
