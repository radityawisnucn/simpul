import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/bills/domain/bill.dart';
import 'package:simpul/features/bills/presentation/bills_controller.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/tour/data/tour_store.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_bills_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/fake_tour_store.dart';
import '../support/pump_app.dart';

/// Signed in, with the sample data, the tour store given.
Future<ProviderContainer> _app(
  WidgetTester tester,
  FakeTourStore store, {
  bool sample = true,
}) async {
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    // The sample user has one recurring item, so the Bills step shows.
    bills: sample
        ? FakeBillsRepository(
            bills: [
              Bill(
                id: 'listrik',
                name: 'Listrik',
                kind: BillKind.expense,
                amountMinor: 320000,
                cycle: BillCycle.monthly,
                nextDue: DateTime(2026, 12, 9),
                monthlyEquivalentMinor: 320000,
              ),
            ],
          )
        : null,
    overrides: [
      tourStoreProvider.overrideWithValue(store),
      if (sample) billsEnabledProvider.overrideWithValue(true),
    ],
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  if (sample) container.read(sampleDataProvider.notifier).use();
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('the tour starts for a user who has not seen it', (tester) async {
    await _app(tester, FakeTourStore());

    expect(find.text('LANGKAH 1 DARI 4'), findsOneWidget);
    expect(find.text('Catat pengeluaran'), findsOneWidget);
  });

  testWidgets('it waits for bills that failed to load', (tester) async {
    final bills = FakeBillsRepository(
      bills: [
        Bill(
          id: 'b1',
          name: 'Kos',
          kind: BillKind.expense,
          amountMinor: 1750000,
          cycle: BillCycle.monthly,
          nextDue: DateTime(2027),
        ),
      ],
    )..listError = StateError('down');
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      overrides: [tourStoreProvider.overrideWithValue(FakeTourStore())],
      money: FakeMoneyRepository(serverView),
      bills: bills,
    );
    expect(byId(SemanticsIds.tourSkipButton), findsNothing);

    bills.listError = null;
    ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).invalidate(billsProvider);
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.tourSkipButton), findsOneWidget);
  });

  testWidgets('skipping ends it for good', (tester) async {
    final store = FakeTourStore();
    await _app(tester, store);

    await tapId(tester, SemanticsIds.tourSkipButton);
    expect(find.text('Catat pengeluaran'), findsNothing);
    expect(store.seen_, isNotEmpty);

    await _app(tester, store);
    expect(find.text('LANGKAH 1 DARI 4'), findsNothing);
  });

  testWidgets('Next walks the four steps to the summary and Home', (
    tester,
  ) async {
    final store = FakeTourStore();
    await _app(tester, store);

    await tapId(tester, SemanticsIds.tourNextButton);
    expect(find.text('LANGKAH 2 DARI 4'), findsOneWidget);
    expect(find.text('Tiap Budget punya tenggat'), findsOneWidget);

    await tapId(tester, SemanticsIds.tourNextButton);
    expect(find.text('LANGKAH 3 DARI 4'), findsOneWidget);
    expect(find.text('Target tabungan'), findsOneWidget);
    // The page behind the card is the first target.
    expect(find.text('Dana Darurat'), findsWidgets);
    expect(byId(SemanticsIds.budgetDetailProgressText), findsOneWidget);

    await tapId(tester, SemanticsIds.tourNextButton);
    expect(find.text('LANGKAH 4 DARI 4'), findsOneWidget);

    await tapId(tester, SemanticsIds.tourNextButton);
    expect(find.text('Tur selesai.'), findsOneWidget);
    expect(store.seen_, isEmpty, reason: 'seen only once it is over');

    await tapId(tester, SemanticsIds.tourDoneHomeButton);
    expect(find.text('Tur selesai.'), findsNothing);
    expect(store.seen_, isNotEmpty);
  });

  testWidgets('Record opens Add with a hint; saving shows what was recorded', (
    tester,
  ) async {
    await _app(tester, FakeTourStore());

    await tapId(tester, SemanticsIds.tourRecordButton);
    expect(byId(SemanticsIds.tourHintText), findsOneWidget);
    expect(find.text('LANGKAH 1 DARI 4'), findsNothing);

    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.Makan');
    await type(tester, '25 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(find.text('Tercatat'), findsOneWidget);
    await tapId(tester, SemanticsIds.tourNextButton);
    expect(find.text('Tiap Budget punya tenggat'), findsOneWidget);
  });

  testWidgets('leaving Add without saving shows the same step again', (
    tester,
  ) async {
    final container = await _app(tester, FakeTourStore());
    final before = container.read(journalProvider).length;

    await tapId(tester, SemanticsIds.tourRecordButton);
    await tapId(tester, SemanticsIds.addBackButton);

    expect(find.text('Catat pengeluaran'), findsOneWidget);
    expect(find.text('Tercatat'), findsNothing);
    expect(container.read(journalProvider).length, before);
  });

  testWidgets('a store that fails means no tour, not a crash', (tester) async {
    await _app(tester, FakeTourStore(fails: true));

    expect(find.text('LANGKAH 1 DARI 4'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a user with nothing set up gets no tour', (tester) async {
    await _app(tester, FakeTourStore(), sample: false);

    expect(find.text('LANGKAH 1 DARI 4'), findsNothing);
  });

  testWidgets('Settings replays a tour that was already seen', (tester) async {
    final store = FakeTourStore();
    await _app(tester, store);
    await tapId(tester, SemanticsIds.tourSkipButton);

    await tapId(tester, SemanticsIds.homeAvatarButton);
    await tapId(tester, SemanticsIds.spaceSettingsButton);
    await tapId(tester, SemanticsIds.settingsTourButton);

    expect(find.text('LANGKAH 1 DARI 4'), findsOneWidget);
  });
}
