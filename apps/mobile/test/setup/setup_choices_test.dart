import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/bills/domain/bill.dart';
import 'package:simpul/features/cards/domain/member_card.dart';
import 'package:simpul/features/setup/data/onboarding_repository.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';
import 'package:simpul/features/setup/presentation/setup_controller.dart';
import 'package:simpul/features/wealth/domain/asset.dart';

import '../record/record_robot.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_bills_repository.dart';
import '../support/fake_cards_repository.dart';
import '../support/fake_onboarding_repository.dart';
import '../support/fake_wealth_repository.dart';
import '../support/pump_app.dart';

const _wallet = SetupWallet(
  id: 'w1',
  name: 'Gaji',
  institutionCode: 'bca',
  institutionName: 'BCA',
  type: WalletType.bank,
  currency: 'IDR',
  budgeted: true,
  balanceMinor: 2000000,
);

const _asset = AssetInput(
  klass: AssetClass.gold,
  name: 'Emas',
  quantity: '2',
  currentPrice: '1900000',
  currency: 'IDR',
);

SetupDraft _full(SetupDraft d) => d
    .copyWith(
      picks: SetupPick.values.toSet(),
      assets: [(id: 'a1', input: _asset)],
      cards: [
        (
          id: 'c1',
          name: 'Kopi',
          number: '12345',
          format: CodeFormat.qr,
          color: const Color(0xFF4A20D8),
          category: CardCategory.other,
          note: null,
        ),
      ],
    )
    .saveWallet(_wallet)
    .saveBill(
      const SetupBill(
        id: 'b1',
        name: 'Internet',
        amountMinor: 350000,
        dueDay: 5,
        leafId: 'w1',
      ),
    );

String _pick(String name) => '${SemanticsIds.setupPickItem}.$name';

void main() {
  late FakeOnboardingRepository setup;
  late FakeBillsRepository bills;
  late FakeWealthRepository wealth;
  late FakeCardsRepository cards;
  late ProviderContainer container;

  Future<void> open(
    WidgetTester tester, [
    SetupDraft Function(SetupDraft)? change,
  ]) async {
    setup = FakeOnboardingRepository();
    bills = FakeBillsRepository();
    wealth = FakeWealthRepository();
    cards = FakeCardsRepository();
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(isOnboarded: false),
      overrides: [onboardingRepositoryProvider.overrideWithValue(setup)],
      bills: bills,
      wealth: wealth,
      cards: cards,
    );
    container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    if (change != null) {
      container.read(setupControllerProvider.notifier).apply(change);
      await tester.pumpAndSettle();
    }
  }

  SetupDraft draft() => container.read(setupControllerProvider);

  testWidgets('a choice is a tap; Wallets cannot be taken off', (tester) async {
    await open(tester);
    expect(draft().picks, {SetupPick.wallets, SetupPick.budgets});
    await tapId(tester, _pick('budgets'));
    await tapId(tester, _pick('bills'));
    await tapId(tester, _pick('wallets'));
    expect(draft().picks, {SetupPick.wallets, SetupPick.bills});
  });

  testWidgets('goals and bills are filled in, changed and skipped', (
    tester,
  ) async {
    await open(
      tester,
      (d) => d
          .copyWith(
            picks: {
              SetupPick.wallets,
              SetupPick.goals,
              SetupPick.bills,
              SetupPick.assets,
              SetupPick.cards,
            },
          )
          .saveWallet(_wallet),
    );
    await openPath(tester, '/setup/pockets');
    await tapId(tester, SemanticsIds.setupNextButton);

    await tapId(tester, '${SemanticsIds.setupIdeaItem}.holiday');
    // The form of the app: an amount and a date are needed.
    await tapId(tester, SemanticsIds.targetSaveButton);
    expect(byId(SemanticsIds.targetErrorText), findsOneWidget);
    expect(byId(SemanticsIds.targetAccountButton), findsNothing);
    await enter(tester, SemanticsIds.targetAmountInput, '5000000');
    await tapId(tester, SemanticsIds.targetDateButton);
    final day = DateTime.now().add(const Duration(days: 1));
    final tomorrow = byId(
      '${SemanticsIds.targetDayItem}.${DateFormat('yyyy-MM-dd').format(day)}',
    );
    await tester.ensureVisible(tomorrow);
    await tester.pumpAndSettle();
    await tester.tap(tomorrow);
    await tester.pumpAndSettle();
    await tapId(tester, SemanticsIds.targetSaveButton);
    final goal = draft().goals.single;
    expect((goal.name, goal.targetMinor), ('Liburan', 5000000));
    expect(goal.date, DateTime(day.year, day.month, day.day));

    // It is a ticket now: a tap opens it again, and it can go.
    await tapId(tester, '${SemanticsIds.setupItem}.${goal.id}');
    expect(textIn(SemanticsIds.targetAmountInput, '5.000.000'), findsOneWidget);
    await enter(tester, SemanticsIds.targetNameInput, 'Bali');
    await tapId(tester, SemanticsIds.targetSaveButton);
    expect(draft().goals.single.name, 'Bali');
    await tapId(tester, '${SemanticsIds.setupItem}.${goal.id}');
    await tapId(tester, SemanticsIds.targetRemoveButton);
    expect(draft().goals, isEmpty);
    await tapId(tester, SemanticsIds.setupSkipButton);

    await tapId(tester, '${SemanticsIds.setupIdeaItem}.internet');
    await enter(tester, SemanticsIds.setupItemAmountInput, '350000');
    await tapId(tester, '${SemanticsIds.setupItemDayItem}.5');
    await tapId(tester, SemanticsIds.setupItemSaveButton);
    final bill = draft().bills.single;
    expect((bill.name, bill.dueDay, bill.leafId), ('Internet', 5, 'w1'));
    await tapId(tester, SemanticsIds.setupNextButton);

    // Both offer a start, and can be left out.
    expect(byId('${SemanticsIds.setupIdeaItem}.gold'), findsOneWidget);
    await tapId(tester, SemanticsIds.setupSkipButton);
    await tapId(tester, SemanticsIds.setupSkipButton);
    expect(byId(SemanticsIds.setupReviewSaveButton), findsOneWidget);
    expect(find.text('Internet'), findsOneWidget);
  });

  testWidgets('an idea opens the form of the app, started', (tester) async {
    await open(
      tester,
      (d) => d.copyWith(picks: SetupPick.values.toSet()).saveWallet(_wallet),
    );
    await openPath(tester, '/setup/assets');
    await tapId(tester, '${SemanticsIds.setupIdeaItem}.gold');
    await enter(tester, SemanticsIds.wealthFormQuantityInput, '10');
    await enter(tester, SemanticsIds.wealthFormNowPriceInput, '1900000');
    await tapId(tester, SemanticsIds.wealthFormSaveButton);
    expect(draft().assets.single.input.klass, AssetClass.gold);
    expect(draft().assets.single.input.name, 'Emas');

    await openPath(tester, '/setup/cards');
    await tapId(tester, '${SemanticsIds.setupIdeaItem}.alfamart');
    await enter(tester, SemanticsIds.cardFormNumberInput, '12345');
    await tapId(tester, SemanticsIds.cardFormSaveButton);
    expect(draft().cards.single.name, 'Alfamart');
    // The rest stay a tap away.
    expect(byId('${SemanticsIds.setupIdeaItem}.alfamart'), findsNothing);
    expect(byId('${SemanticsIds.setupIdeaItem}.indomaret'), findsOneWidget);
  });

  testWidgets('the forms of the app fill the draft, nothing is sent', (
    tester,
  ) async {
    await open(
      tester,
      (d) => d.copyWith(picks: SetupPick.values.toSet()).saveWallet(_wallet),
    );
    await openPath(tester, '/setup/cards');
    await tapId(tester, SemanticsIds.setupItemAddButton);
    await enter(tester, SemanticsIds.cardFormNameInput, 'Kopi');
    await enter(tester, SemanticsIds.cardFormNumberInput, '12345');
    await tapId(tester, SemanticsIds.cardFormSaveButton);
    expect(draft().cards.single.number, '12345');
    expect(cards.calls.where((c) => c == 'create'), isEmpty);

    final id = draft().cards.single.id;
    await tapId(tester, '${SemanticsIds.setupItemRemoveButton}.$id');
    expect(draft().cards, isEmpty);

    await openPath(tester, '/setup/assets');
    await tapId(tester, SemanticsIds.setupItemAddButton);
    expect(byId(SemanticsIds.wealthFormSaveButton), findsOneWidget);
  });

  testWidgets('bills, assets and cards go after the setup, to its Wallets', (
    tester,
  ) async {
    await open(tester, _full);
    await openPath(tester, '/setup/review');
    await tapId(tester, SemanticsIds.setupReviewSaveButton);

    expect(setup.calls, hasLength(1));
    final bill = (await bills.list()).bills.single;
    expect((bill.name, bill.accountId), ('Internet', 'srv-w1'));
    expect(bill.cycle, BillCycle.monthly);
    expect((await wealth.list()).single.name, 'Emas');
    expect((await cards.list()).single.name, 'Kopi');
    expect(byId(SemanticsIds.setupDoneUnsavedText), findsNothing);
  });

  testWidgets('what fails is counted, and trying again sends only that', (
    tester,
  ) async {
    await open(tester, _full);
    bills.writeError = DioException(requestOptions: RequestOptions());
    await openPath(tester, '/setup/review');
    await tapId(tester, SemanticsIds.setupReviewSaveButton);
    // The setup itself is saved, so the user is not held up.
    expect(byId(SemanticsIds.setupDoneUnsavedText), findsOneWidget);
    expect(find.textContaining('3 isian'), findsOneWidget);

    // One of them had arrived after all.
    bills.writeError = null;
    await wealth.create(_asset);
    await tapId(tester, SemanticsIds.setupDoneRetryButton);
    expect(byId(SemanticsIds.setupDoneUnsavedText), findsNothing);
    expect((await bills.list()).bills, hasLength(1));
    expect(await wealth.list(), hasLength(1));
    expect(await cards.list(), hasLength(1));
    expect(setup.calls, hasLength(1));
  });

  testWidgets(
    'the first and the last screen fit a small phone with large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await pumpApp(tester, FakeAuthRepository());
      ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      ).read(setupControllerProvider.notifier).apply(_full);
      for (final step in [
        'choose',
        'goals',
        'bills',
        'assets',
        'cards',
        'keep',
      ]) {
        await openPath(tester, '/setup/$step');
        expect(tester.takeException(), isNull, reason: step);
      }
    },
  );
}
