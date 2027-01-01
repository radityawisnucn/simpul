import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/file_sharer.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/fake_speech.dart';
import '../support/pump_app.dart';

class _Sharer implements FileSharer {
  final files = <({String name, Uint8List bytes, String mimeType})>[];

  @override
  Future<ShareOutcome> shareFile({
    required String name,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    files.add((name: name, bytes: bytes, mimeType: mimeType));
    return ShareOutcome.unknown;
  }
}

MoneyView _view({List<GoalPart>? parts}) {
  final budgets = [
    BudgetView(
      id: 'g1',
      name: 'Liburan Bali',
      remainingMinor: 2000000,
      limitMinor: 8000000,
      target: true,
      kind: 'SAVINGS',
      targetDate: DateTime(2030, 6, 30),
      parts:
          parts ??
          const [
            (name: 'Tiket', amountMinor: 1500000, paid: false),
            (name: 'Penginapan', amountMinor: 3000000, paid: false),
          ],
    ),
    const BudgetView(
      id: 'g2',
      name: 'Laptop',
      remainingMinor: 50000,
      limitMinor: 5000000,
      target: true,
      kind: 'SAVINGS',
    ),
  ];
  return MoneyView(
    currency: 'IDR',
    budgets: budgets,
    freeFundsMinor: 400000,
    wallets: [
      WalletView(
        id: 'a1',
        institutionCode: 'jago',
        institutionName: 'Jago',
        name: 'Utama',
        currency: 'IDR',
        budgeted: true,
        balanceMinor: 2450000,
        freeFundsMinor: 400000,
        budgets: budgets,
      ),
    ],
  );
}

String _part(int i) => '${SemanticsIds.goalPartItem}.$i';
String _name(int i) => '${SemanticsIds.goalPartNameInput}.$i';
String _amount(int i) => '${SemanticsIds.goalPartAmountInput}.$i';

String _typed(WidgetTester tester, String id) => tester
    .widget<EditableText>(
      find.descendant(of: byId(id), matching: find.byType(EditableText)),
    )
    .controller
    .text;

void main() {
  testWidgets('the Target tab opens on tickets and fills parts in order', (
    tester,
  ) async {
    await signedIn(tester, view: _view());
    await tapId(tester, SemanticsIds.navGoalsTab);

    expect(find.textContaining('tersimpan'), findsNothing);
    expect(byId(SemanticsIds.goalsTickets), findsOneWidget);
    expect(find.text('2 rincian'), findsOneWidget);
    expect(textIn(_part(0), 'Rp 1.500.000 terkumpul'), findsOneWidget);
    expect(find.text('Rp 500.000 dari 3.000.000'), findsOneWidget);
    expect(find.text('Belum dibagi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the arrows go round the tickets', (tester) async {
    await signedIn(tester, view: _view());
    await tapId(tester, SemanticsIds.navGoalsTab);
    await tapId(tester, SemanticsIds.goalsNextButton);
    expect(isSelected(tester, '${SemanticsIds.budgetsItem}.g2'), isTrue);
    expect(byId(_part(0)), findsNothing);

    await tapId(tester, SemanticsIds.goalsPreviousButton);
    await tapId(tester, SemanticsIds.goalsPreviousButton);
    // Before the first comes the last: a new goal.
    expect(byId(SemanticsIds.targetSlider), findsNothing);
    await tapId(tester, SemanticsIds.budgetsNewTargetButton);
    expect(byId(SemanticsIds.targetNameInput), findsOneWidget);
  });

  testWidgets('parts above the target raise it in one request', (tester) async {
    final (money, _) = await signedIn(tester, view: _view());
    await tapId(tester, SemanticsIds.navGoalsTab);
    await tapId(tester, SemanticsIds.goalPartsEditButton);
    expect(_typed(tester, _name(1)), 'Penginapan');

    await tapId(tester, SemanticsIds.goalPartAddButton);
    await enter(tester, _name(2), 'Jajan');
    await tapId(tester, SemanticsIds.goalPartsSaveButton);
    expect(byId(SemanticsIds.goalPartsErrorText), findsOneWidget);
    expect(money.calls, isEmpty);

    await enter(tester, _amount(2), '4000000');
    await tester.pumpAndSettle();
    expect(find.text('Jumlah target naik jadi Rp 8.500.000.'), findsOneWidget);
    await tapId(tester, SemanticsIds.goalPartsSaveButton);
    final args = money.calls.single.args;
    expect(args['targetMinor'], 8500000);
    expect(args['parts'], const [
      (name: 'Tiket', amountMinor: 1500000, paid: false),
      (name: 'Penginapan', amountMinor: 3000000, paid: false),
      (name: 'Jajan', amountMinor: 4000000, paid: false),
    ]);
    expect(byId(SemanticsIds.goalPartsSaveButton), findsNothing);
  });

  testWidgets('a paid part is covered and frees the savings for the rest', (
    tester,
  ) async {
    await signedIn(
      tester,
      view: _view(
        parts: const [
          (name: 'Tiket', amountMinor: 1500000, paid: true),
          (name: 'Penginapan', amountMinor: 3000000, paid: false),
        ],
      ),
    );
    await tapId(tester, SemanticsIds.navGoalsTab);
    expect(find.text('Rp 1.500.000 sudah dibayar'), findsOneWidget);
    expect(find.text('Rp 2.000.000 dari 3.000.000'), findsOneWidget);
    // 2.000.000 saved and 1.500.000 paid, of 8.000.000.
    expect(find.text('43%'), findsOneWidget);
  });

  testWidgets('marking a part as paid offers the expense, filled in', (
    tester,
  ) async {
    final view = _view();
    final (money, _) = await signedIn(
      tester,
      view: view.copyWith(
        wallets: [
          const WalletView(
            id: 'a0',
            institutionCode: 'bca',
            institutionName: 'BCA',
            name: 'Gaji',
            currency: 'IDR',
            budgeted: true,
            balanceMinor: 900000,
            freeFundsMinor: 900000,
          ),
          ...view.wallets,
        ],
      ),
    );
    await tapId(tester, SemanticsIds.navGoalsTab);
    await tapId(tester, '${SemanticsIds.goalPartPaidButton}.0');

    expect(money.calls.single.args['parts'], const [
      (name: 'Tiket', amountMinor: 1500000, paid: true),
      (name: 'Penginapan', amountMinor: 3000000, paid: false),
    ]);
    await tester.tap(find.text('Catat'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1.500.000'), findsWidgets);
    expect(find.textContaining('Jago · Utama'), findsWidgets);
    expect(find.text('Liburan Bali'), findsWidgets);
    expect(find.textContaining('Tiket ·'), findsNothing);
    expect(byId(SemanticsIds.addSaveButton), findsOneWidget);
    expect(money.calls, hasLength(1), reason: 'the user saves the expense');
  });

  testWidgets('removing every part keeps the target', (tester) async {
    final (money, _) = await signedIn(tester, view: _view());
    await tapId(tester, SemanticsIds.navGoalsTab);
    await tapId(tester, SemanticsIds.goalPartsEditButton);
    for (var i = 0; i < 2; i++) {
      await tapId(tester, '${SemanticsIds.goalPartRemoveButton}.0');
    }
    await tapId(tester, SemanticsIds.goalPartsSaveButton);
    expect(money.calls.single.args['parts'], isEmpty);
    expect(money.calls.single.args['targetMinor'], isNull);
  });

  testWidgets('the shared picture has no amount until asked', (tester) async {
    final sharer = _Sharer();
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      money: FakeMoneyRepository(_view()),
      overrides: [fileSharerProvider.overrideWithValue(sharer)],
    );
    await tapId(tester, SemanticsIds.navGoalsTab);
    await tapId(tester, SemanticsIds.goalShareButton);
    final sheet = find.byType(BottomSheet);
    Finder inSheet(String text) =>
        find.descendant(of: sheet, matching: find.textContaining(text));
    expect(inSheet('Penginapan'), findsOneWidget);
    expect(inSheet('Rp'), findsNothing);

    await tapId(tester, SemanticsIds.goalShareAmountsSwitch);
    expect(inSheet('Rp 3.000.000'), findsOneWidget);

    await tester.ensureVisible(byId(SemanticsIds.goalShareSendButton));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(byId(SemanticsIds.goalShareSendButton));
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pumpAndSettle();
    expect(sharer.files.single.name, 'target-liburan-bali.png');
    expect(sharer.files.single.mimeType, 'image/png');
    expect(sharer.files.single.bytes.sublist(1, 4), 'PNG'.codeUnits);
  });

  testWidgets('large text on a small phone does not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final (_, container) = await signedIn(tester, view: _view());
    container.read(routerProvider).go('/goals');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tapId(tester, SemanticsIds.goalPartsEditButton);
    expect(tester.takeException(), isNull);
    await tapId(tester, SemanticsIds.goalPartsCloseButton);
    await tapId(tester, SemanticsIds.goalShareButton);
    expect(tester.takeException(), isNull);
    await tapId(tester, SemanticsIds.goalShareCloseButton);
    unawaited(container.read(routerProvider).push('/targets/new'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  group('quick add', () {
    Future<FakeMoneyRepository> open(
      WidgetTester tester, [
      FakeSpeech? speech,
    ]) async {
      final (money, container) = await signedIn(
        tester,
        view: _view(),
        speech: speech,
      );
      unawaited(container.read(routerProvider).push('/targets/new'));
      await tester.pumpAndSettle();
      // One sentence is an offer, not the first field.
      expect(byId(SemanticsIds.targetQuickInput), findsNothing);
      await tapId(tester, SemanticsIds.targetQuickButton);
      return money;
    }

    testWidgets('speech becomes text, then the form, and saves on request', (
      tester,
    ) async {
      final money = await open(
        tester,
        FakeSpeech(
          line: 'liburan ke Jepang tiket 6 juta hotel 4 juta bulan Juni 2030',
        ),
      );
      await tapId(tester, SemanticsIds.targetQuickMicButton);

      expect(_typed(tester, SemanticsIds.targetQuickInput), contains('Jepang'));
      expect(_typed(tester, SemanticsIds.targetNameInput), 'Liburan ke Jepang');
      expect(_typed(tester, SemanticsIds.targetAmountInput), '10.000.000');
      expect(_typed(tester, _name(1)), 'Hotel');
      expect(money.created, isEmpty, reason: 'nothing is made from speech');

      await tapId(tester, SemanticsIds.targetSaveButton);
      final made = money.created.single;
      expect(made['name'], 'Liburan ke Jepang');
      expect(made['targetMinor'], 10000000);
      expect(made['targetDate'], DateTime(2030, 6, 30));
      expect(made['parts'], const [
        (name: 'Tiket', amountMinor: 6000000, paid: false),
        (name: 'Hotel', amountMinor: 4000000, paid: false),
      ]);
    });

    testWidgets('speech that fails says so and keeps what was typed', (
      tester,
    ) async {
      await open(tester, FakeSpeech(fails: true));
      await enter(tester, SemanticsIds.targetQuickInput, 'laptop');
      await tapId(tester, SemanticsIds.targetQuickMicButton);
      expect(byId(SemanticsIds.targetQuickNoteText), findsOneWidget);
      expect(_typed(tester, SemanticsIds.targetQuickInput), 'laptop');
    });

    testWidgets('the target follows the parts until one is typed', (
      tester,
    ) async {
      await open(tester);
      await tapId(tester, SemanticsIds.goalPartAddButton);
      await enter(tester, _name(0), 'Tiket');
      await enter(tester, _amount(0), '2000000');
      expect(_typed(tester, SemanticsIds.targetAmountInput), '2.000.000');

      await enter(tester, SemanticsIds.targetAmountInput, '1000000');
      await enter(tester, SemanticsIds.targetNameInput, 'Trip');
      await tapId(tester, SemanticsIds.targetSaveButton);
      expect(
        find.text('Rincian lebih besar dari jumlah target.'),
        findsOneWidget,
      );
    });

    testWidgets('without a recogniser there is only the field', (tester) async {
      await open(tester, FakeSpeech(exists: false));
      expect(byId(SemanticsIds.targetQuickMicButton), findsNothing);
      expect(byId(SemanticsIds.targetQuickInput), findsOneWidget);
    });
  });
}
