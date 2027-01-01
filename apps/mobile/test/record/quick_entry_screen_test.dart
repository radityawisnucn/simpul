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

TextEditingController _line(WidgetTester tester) => tester
    .widget<TextField>(
      find.descendant(
        of: byId(SemanticsIds.addQuickInput),
        matching: find.byType(TextField),
      ),
    )
    .controller!;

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
    await quickAdd(tester, 'jual sepeda 5jt');
    await tapId(tester, SemanticsIds.addKindButton);
    await tapId(tester, '${SemanticsIds.addKindItem}.income');

    expect(textIn(SemanticsIds.addAmountText, 'Rp 5.000.000'), findsOneWidget);
    expect(_note(tester), 'jual sepeda');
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
    final today = DateTime.now();
    // On the first of a month the calendar is at yesterday's month.
    if (today.day == 1) await tapId(tester, '${SemanticsIds.addDayItem}.next');
    await tapId(tester, _dayItem(today));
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

  testWidgets('money that comes in makes it income, until the user says so', (
    tester,
  ) async {
    await signedIn(tester, view: _view);
    await quickAdd(tester, 'gaji 5jt');
    expect(textIn(SemanticsIds.addKindButton, 'Pemasukan'), findsOneWidget);
    expect(textIn(SemanticsIds.addAmountText, 'Rp 5.000.000'), findsOneWidget);
    expect(_note(tester), 'gaji');

    await enter(tester, SemanticsIds.addQuickInput, 'gajah 5jt');
    await tester.pumpAndSettle();
    expect(textIn(SemanticsIds.addKindButton, 'Pengeluaran'), findsOneWidget);

    await enter(tester, SemanticsIds.addQuickInput, 'gaji 5jt');
    await tester.pumpAndSettle();
    await tapId(tester, SemanticsIds.addKindButton);
    await tapId(tester, '${SemanticsIds.addKindItem}.expense');
    expect(textIn(SemanticsIds.addKindButton, 'Pengeluaran'), findsOneWidget);
    expect(textIn(SemanticsIds.addAmountText, 'Rp 5.000.000'), findsOneWidget);
  });

  testWidgets('the example names what the user has and fills everything', (
    tester,
  ) async {
    await signedIn(tester, view: _view);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuQuickItem);
    await tapId(tester, '${SemanticsIds.quickExampleItem}.1');

    expect(_line(tester).text, 'Kopi 25rb x 4 pakai Jago budget Makan kemarin');
    expect(textIn(SemanticsIds.addAmountText, 'Rp 100.000'), findsOneWidget);
    // The sum shows, and the keypad goes on from it.
    expect(find.text('25000×4'), findsOneWidget);
    expect(
      textIn(SemanticsIds.addAccountButton, 'Jago · Utama'),
      findsOneWidget,
    );
    expect(textIn(SemanticsIds.addBudgetButton, 'Makan'), findsOneWidget);
    expect(textIn(SemanticsIds.addDayButton, 'Kemarin'), findsOneWidget);
    expect(_note(tester), 'Kopi');
    expect(byId('${SemanticsIds.quickExampleItem}.1'), findsNothing);

    await tapId(tester, SemanticsIds.addQuickButton);
    expect(byId(SemanticsIds.addQuickInput), findsNothing);
    expect(textIn(SemanticsIds.addAmountText, 'Rp 100.000'), findsOneWidget);
    expect(byId('${SemanticsIds.addKeyItem}.='), findsOneWidget);
  });

  testWidgets('a word taken out of the line is out of the form', (
    tester,
  ) async {
    await signedIn(tester, view: _view);
    await quickAdd(tester, 'kopi 25rb gopay kemarin');
    await enter(tester, SemanticsIds.addQuickInput, 'kopi 25rb');
    await tester.pumpAndSettle();
    expect(
      textIn(SemanticsIds.addAccountButton, 'Jago · Utama'),
      findsOneWidget,
    );
    expect(textIn(SemanticsIds.addDayButton, 'Hari ini'), findsOneWidget);
    await enter(tester, SemanticsIds.addQuickInput, 'kopi');
    await tester.pumpAndSettle();
    expect(textIn(SemanticsIds.addAmountText, 'Rp 0'), findsOneWidget);
  });

  testWidgets('what is changed by hand holds while the line goes on', (
    tester,
  ) async {
    await signedIn(tester, view: _view);
    await quickAdd(tester, 'kopi 25rb gopay');
    await pickId(
      tester,
      SemanticsIds.addAccountButton,
      '${SemanticsIds.addAccountOption}.t1',
    );
    await enter(tester, SemanticsIds.addNoteInput, 'kopi susu');
    await enter(tester, SemanticsIds.addQuickInput, 'kopi 25rb gopay kemarin');
    await tester.pumpAndSettle();
    expect(
      textIn(SemanticsIds.addAccountButton, 'Tunai · Dompet'),
      findsOneWidget,
    );
    expect(_note(tester), 'kopi susu');
    expect(textIn(SemanticsIds.addDayButton, 'Kemarin'), findsOneWidget);

    // What the line said is still the line's.
    await enter(tester, SemanticsIds.addQuickInput, 'kopi');
    await tester.pumpAndSettle();
    expect(textIn(SemanticsIds.addAmountText, 'Rp 0'), findsOneWidget);
  });

  testWidgets('a shop picks its category, or the whole one', (tester) async {
    await signedIn(
      tester,
      view: _view,
      catalog: const [
        (id: 'c-food', code: 'food_drinks', income: false),
        (id: 'c-transport', code: 'transport', income: false),
      ],
    );
    await quickAdd(tester, 'grab 25rb');
    expect(
      isSelected(tester, '${SemanticsIds.addCategoryOption}.transport'),
      isTrue,
    );
    expect(_note(tester), 'grab');
  });

  testWidgets('what is said fills the form as it is heard', (tester) async {
    final speech = FakeSpeech(waits: true, line: 'kopi 25 ribu pakai gopay');
    final (money, _) = await signedIn(tester, view: _view, speech: speech);
    await tapId(tester, SemanticsIds.navAddButton);
    // The dots rain while it listens, so nothing settles.
    Future<void> frames() async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    await tester.tap(byId(SemanticsIds.addMenuVoiceItem));
    await frames();
    expect(find.text('Mendengarkan'), findsOneWidget);
    expect(speech.asked!.$1, ['id-ID', 'en-US']);
    expect(speech.asked!.$2, containsAll(['Gopay', 'Makan', 'Grab']));
    speech.say!('kopi 25 ribu');
    await frames();
    expect(textIn(SemanticsIds.addAmountText, 'Rp 25.000'), findsOneWidget);

    await tester.tap(byId(SemanticsIds.quickMicButton));
    await tester.pumpAndSettle();
    expect(speech.stops, 0);
    expect(_line(tester).text, 'kopi 25 ribu pakai gopay');
    expect(
      textIn(SemanticsIds.addAccountButton, 'Gopay · Dompet'),
      findsOneWidget,
    );
    expect(money.calls, isEmpty, reason: 'nothing is saved by itself');
  });

  testWidgets('what is said goes on from what was typed', (tester) async {
    await signedIn(
      tester,
      view: _view,
      speech: FakeSpeech(line: 'lewat gopay kali 4'),
    );
    await quickAdd(tester, 'grab 25rb');
    await tapId(tester, SemanticsIds.quickMicButton);
    expect(_line(tester).text, 'grab 25rb lewat gopay kali 4');
    expect(textIn(SemanticsIds.addAmountText, 'Rp 100.000'), findsOneWidget);
    expect(_note(tester), 'grab');
  });

  testWidgets('of two readings the one that says more is taken', (
    tester,
  ) async {
    await signedIn(
      tester,
      view: _view,
      speech: FakeSpeech(
        lines: ['grab dua lima lewat go pai', 'grab 25.000 lewat gopay'],
      ),
    );
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuVoiceItem);
    expect(_line(tester).text, 'grab 25.000 lewat gopay');
    expect(textIn(SemanticsIds.addAmountText, 'Rp 25.000'), findsOneWidget);
  });

  testWidgets('a failed recogniser says so and typing still works', (
    tester,
  ) async {
    await signedIn(tester, view: _view, speech: FakeSpeech(fails: true));
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await tapId(tester, SemanticsIds.addVoiceButton);

    expect(
      textIn(
        SemanticsIds.quickVoiceErrorText,
        'Suara tidak terbaca. Coba lagi atau ketik saja.',
      ),
      findsOneWidget,
    );
    await enter(tester, SemanticsIds.addQuickInput, 'teh 5k');
    await tester.pumpAndSettle();
    expect(textIn(SemanticsIds.addAmountText, 'Rp 5.000'), findsOneWidget);
  });

  testWidgets('without a recogniser there is no voice button', (tester) async {
    await signedIn(tester, view: _view, speech: FakeSpeech(exists: false));
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    expect(byId(SemanticsIds.addVoiceButton), findsNothing);
    await tapId(tester, SemanticsIds.addQuickButton);
    expect(byId(SemanticsIds.addQuickInput), findsOneWidget);
    expect(byId(SemanticsIds.quickMicButton), findsNothing);
  });

  testWidgets('its buttons are 44 wide and high', (tester) async {
    await signedIn(tester, view: _view);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    void large(String id) {
      final size = tester.getSize(byId(id));
      expect(size.width, greaterThanOrEqualTo(44), reason: id);
      expect(size.height, greaterThanOrEqualTo(44), reason: id);
    }

    large(SemanticsIds.addVoiceButton);
    large(SemanticsIds.addQuickButton);
    await tapId(tester, SemanticsIds.addQuickButton);
    large(SemanticsIds.quickMicButton);
  });

  testWidgets('a line fills what it names and leaves the rest', (tester) async {
    await signedIn(tester, view: _view);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await type(tester, '25 000');
    await tapId(tester, SemanticsIds.addQuickButton);
    await enter(tester, SemanticsIds.addQuickInput, 'kopi gopay');
    await tester.pumpAndSettle();

    expect(textIn(SemanticsIds.addAmountText, 'Rp 25.000'), findsOneWidget);
    expect(
      textIn(SemanticsIds.addAccountButton, 'Gopay · Dompet'),
      findsOneWidget,
    );
    expect(_note(tester), 'kopi');
  });

  testWidgets('what was typed is still there after a look at Transfer', (
    tester,
  ) async {
    await signedIn(tester, view: _view);
    await quickAdd(tester, 'kopi 25 ribu');
    await enter(tester, SemanticsIds.addNoteInput, 'kopi susu');

    await tapId(tester, SemanticsIds.addKindButton);
    await tapId(tester, '${SemanticsIds.addKindItem}.transfer');
    expect(byId(SemanticsIds.addNoteInput), findsNothing);
    expect(byId(SemanticsIds.addQuickInput), findsNothing);
    await tapId(tester, SemanticsIds.addKindButton);
    await tapId(tester, '${SemanticsIds.addKindItem}.expense');

    expect(textIn(SemanticsIds.addAmountText, 'Rp 25.000'), findsOneWidget);
  });

  testWidgets('closing the sheet stops listening', (tester) async {
    final speech = FakeSpeech(waits: true);
    await signedIn(tester, view: _view, speech: speech);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await tester.tap(byId(SemanticsIds.addVoiceButton));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(speech.stops, 0);
    await tester.tap(byId(SemanticsIds.addBackButton));
    await tester.pumpAndSettle();

    expect(speech.stops, 1);
  });

  testWidgets('on an iPhone the line and the amount are over the keyboard', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(393, 852)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 59, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 59, bottom: 34);
    addTearDown(tester.view.reset);
    await signedIn(tester, view: _view);
    await tester.tap(byId(SemanticsIds.navAddButton));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.addMenuQuickItem));
    await tester.pumpAndSettle();
    tester.view
      ..padding = const FakeViewPadding(top: 59)
      ..viewInsets = const FakeViewPadding(bottom: 336);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: byId(SemanticsIds.addQuickInput),
        matching: find.byType(EditableText),
      ),
      'kopi 25rb x 4 gopay',
    );
    await tester.pumpAndSettle();
    final line = tester.getRect(byId(SemanticsIds.addQuickInput));
    final amount = tester.getRect(byId(SemanticsIds.addAmountText));
    expect(line.bottom, lessThanOrEqualTo(852 - 336));
    expect(amount.top, greaterThan(59));
    expect(amount.bottom, lessThan(line.top));
    for (final id in [
      SemanticsIds.addAccountButton,
      SemanticsIds.addDayButton,
    ]) {
      expect(tester.getRect(byId(id)).bottom, lessThan(line.top), reason: id);
    }
    expect(tester.takeException(), isNull);
  });
}
