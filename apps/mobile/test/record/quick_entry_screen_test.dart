import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';

import '../support/fake_speech.dart';
import '../support/pump_app.dart';
import 'record_robot.dart';
import 'server_fixture.dart';

final _view = serverView.copyWith(
  wallets: [
    ...serverView.wallets,
    const WalletView(
      id: 'g1',
      institutionCode: 'cash',
      institutionName: 'Gopay',
      name: 'Dompet',
      currency: 'IDR',
      budgeted: false,
      balanceMinor: 900000,
      freeFundsMinor: 0,
    ),
  ],
);

String _note(WidgetTester tester) => tester
    .widget<TextField>(
      find.descendant(
        of: byId(SemanticsIds.addNoteInput),
        matching: find.byType(TextField),
      ),
    )
    .controller!
    .text;

String _dayItem(DateTime d) =>
    '${SemanticsIds.addDayItem}.${DateFormat('yyyy-MM-dd').format(d)}';

void main() {
  testWidgets('one line fills the form and saves nothing', (tester) async {
    final (money, _) = await signedIn(tester, view: _view);
    await quickAdd(tester, 'kopi 25k gopay kemarin');

    expect(textIn(SemanticsIds.addAmountText, 'Rp 25.000'), findsOneWidget);
    expect(
      textIn(SemanticsIds.addAccountButton, 'Gopay · Dompet'),
      findsOneWidget,
    );
    expect(textIn(SemanticsIds.addDayButton, 'Kemarin'), findsOneWidget);
    expect(_note(tester), 'kopi');
    expect(money.calls, isEmpty);

    await tapId(tester, SemanticsIds.addSaveButton);
    final call = money.calls.single;
    expect(call.args['accountId'], 'g1');
    expect(call.args['amountMinor'], 25000);
    expect(call.args['note'], 'kopi');
    final now = DateTime.now();
    expect(
      call.at.difference(now).inHours,
      inInclusiveRange(-24, -23),
      reason: 'a day back from the moment of saving',
    );
  });

  testWidgets('switching to income keeps what the line filled', (tester) async {
    final (money, _) = await signedIn(tester, view: _view);
    await quickAdd(tester, 'gaji 5jt');
    await tapId(tester, SemanticsIds.addKindButton);
    await tapId(tester, '${SemanticsIds.addKindItem}.income');

    expect(textIn(SemanticsIds.addAmountText, 'Rp 5.000.000'), findsOneWidget);
    expect(_note(tester), 'gaji');
    await tapId(tester, SemanticsIds.addSaveButton);
    expect(money.calls.single.method, 'income');
  });

  testWidgets('a Budget name picks the Budget', (tester) async {
    await signedIn(tester, view: _view);
    await quickAdd(tester, 'makan 10rb');

    expect(textIn(SemanticsIds.addBudgetButton, 'Makan'), findsOneWidget);
    expect(_note(tester), isEmpty);
  });

  testWidgets('a day the line named can be changed', (tester) async {
    await signedIn(tester, view: _view);
    await quickAdd(tester, 'kopi kemarin');
    await tapId(tester, SemanticsIds.addDayButton);
    await tapId(tester, _dayItem(DateTime.now()));
    expect(textIn(SemanticsIds.addDayButton, 'Hari ini'), findsOneWidget);
  });

  testWidgets('a line can name a category once the catalog is there', (
    tester,
  ) async {
    await signedIn(
      tester,
      view: _view,
      catalog: const [
        (id: 'c-food', code: 'food_drinks', income: false),
        (id: 'c-transport', code: 'transport', income: false),
      ],
    );
    await quickAdd(tester, 'transportasi 10rb');

    expect(
      isSelected(tester, '${SemanticsIds.addCategoryOption}.transport'),
      isTrue,
    );
  });

  testWidgets('an example is put in the field, the arrow sends it', (
    tester,
  ) async {
    await signedIn(tester, view: _view);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuQuickItem);
    // Nothing typed yet: nothing to send.
    await tapId(tester, SemanticsIds.addQuickFillButton);
    expect(byId(SemanticsIds.addQuickInput), findsOneWidget);

    await tapId(tester, '${SemanticsIds.quickExampleItem}.1');
    await tapId(tester, SemanticsIds.addQuickFillButton);
    expect(textIn(SemanticsIds.addAmountText, 'Rp 25.000'), findsOneWidget);
    expect(_note(tester), 'kopi');
  });

  testWidgets('voice writes what was said, to check before it is used', (
    tester,
  ) async {
    final (money, _) = await signedIn(
      tester,
      view: _view,
      speech: FakeSpeech(line: 'kopi 25 ribu'),
    );
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuVoiceItem);

    expect(find.text('kopi 25 ribu'), findsOneWidget);
    expect(byId(SemanticsIds.addAmountText), findsNothing);
    await tapId(tester, SemanticsIds.addQuickFillButton);
    expect(textIn(SemanticsIds.addAmountText, 'Rp 25.000'), findsOneWidget);
    expect(money.calls, isEmpty);
  });

  testWidgets('a failed recogniser says so and typing still works', (
    tester,
  ) async {
    await signedIn(tester, view: _view, speech: FakeSpeech(fails: true));
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuVoiceItem);

    expect(
      textIn(
        SemanticsIds.quickVoiceErrorText,
        'Suara tidak terbaca. Coba lagi atau ketik saja.',
      ),
      findsOneWidget,
    );
    await enter(tester, SemanticsIds.addQuickInput, 'teh 5k');
    await tapId(tester, SemanticsIds.addQuickFillButton);
    expect(textIn(SemanticsIds.addAmountText, 'Rp 5.000'), findsOneWidget);
  });

  testWidgets('without a recogniser the menu has no voice row', (tester) async {
    await signedIn(tester, view: _view, speech: FakeSpeech(exists: false));
    await tapId(tester, SemanticsIds.navAddButton);

    expect(byId(SemanticsIds.addMenuVoiceItem), findsNothing);
    await tapId(tester, SemanticsIds.addMenuAssetItem);
    expect(find.text('Aset baru'), findsOneWidget);
  });

  testWidgets('what was typed is still there after a look at Transfer', (
    tester,
  ) async {
    await signedIn(tester, view: _view);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuQuickItem);
    await enter(tester, SemanticsIds.addQuickInput, 'kopi 25 ribu');
    await tapId(tester, SemanticsIds.addQuickFillButton);
    await enter(tester, SemanticsIds.addNoteInput, 'kopi susu');

    await tapId(tester, SemanticsIds.addKindButton);
    await tapId(tester, '${SemanticsIds.addKindItem}.transfer');
    expect(byId(SemanticsIds.addNoteInput), findsNothing);
    await tapId(tester, SemanticsIds.addKindButton);
    await tapId(tester, '${SemanticsIds.addKindItem}.expense');

    expect(textIn(SemanticsIds.addAmountText, 'Rp 25.000'), findsOneWidget);
    expect(_note(tester), 'kopi susu');
  });

  testWidgets('closing the voice sheet stops listening', (tester) async {
    final speech = FakeSpeech(waits: true);
    await signedIn(tester, view: _view, speech: speech);
    await tapId(tester, SemanticsIds.navAddButton);
    // The dots rain while it listens, so nothing settles.
    await tester.tap(byId(SemanticsIds.addMenuVoiceItem));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(speech.stops, 0);
    await tester.tap(byId(SemanticsIds.quickBackButton));
    await tester.pumpAndSettle();

    expect(speech.stops, 1);
  });

  testWidgets('the words show as they are heard; stop puts them in the field', (
    tester,
  ) async {
    final speech = FakeSpeech(waits: true, line: 'kopi 25 ribu');
    await signedIn(tester, view: _view, speech: speech);
    await tapId(tester, SemanticsIds.navAddButton);
    // The dots rain while it listens, so nothing settles.
    Future<void> frames() async {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    await tester.tap(byId(SemanticsIds.addMenuVoiceItem));
    await frames();
    expect(
      textIn(SemanticsIds.quickVoiceStateText, 'Mendengarkan'),
      findsOneWidget,
    );
    speech.say!('kopi dua');
    await frames();
    expect(find.text('kopi'), findsOneWidget);
    expect(find.text('dua'), findsOneWidget);
    expect(byId(SemanticsIds.addQuickInput), findsNothing);

    await tester.tap(byId(SemanticsIds.quickMicButton));
    await tester.pumpAndSettle();
    expect(speech.stops, 0);
    expect(find.text('kopi 25 ribu'), findsOneWidget);
    await tapId(tester, SemanticsIds.addQuickFillButton);
    expect(textIn(SemanticsIds.addAmountText, 'Rp 25.000'), findsOneWidget);
  });
}
