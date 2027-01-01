import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/money_keys.dart';
import 'package:simpul/core/platform_capabilities.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/setup/presentation/figure_head.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

import '../support/pump_app.dart';

void main() {
  late TextEditingController amount;
  late List<String> told;

  Future<void> pump(
    WidgetTester tester, {
    String currency = 'IDR',
    double above = 0,
  }) async {
    amount = TextEditingController();
    told = [];
    addTearDown(amount.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [ownNumberPadProvider.overrideWithValue(true)],
        child: MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => MoneyPad(child: child!),
          home: Scaffold(
            body: ListView(
              children: [
                SizedBox(height: above),
                FigureHead(
                  currency: currency,
                  amount: amount,
                  onAmount: told.add,
                ),
                const SizedBox(height: 600),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> press(WidgetTester tester, String keys) async {
    for (final k in keys.split(' ')) {
      await tester.tap(byId('${SemanticsIds.moneyKeysItem}.$k'));
    }
    await tester.pump();
  }

  testWidgets('000 twice in a row, and never at the start', (tester) async {
    await pump(tester);
    expect(byId('${SemanticsIds.moneyKeysItem}.1'), findsNothing);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);

    await press(tester, '000 000');
    expect(amount.text, '');
    await press(tester, '2 5 000 000');
    expect(amount.text, '25.000.000');
    expect(told.last, '25.000.000');
    // Past the largest amount it stays as it is.
    await press(tester, '000 000 000');
    expect(amount.text, '25.000.000.000');
    await press(tester, 'back back back back');
    expect(amount.text, '2.500.000');

    await tester.tap(byId(SemanticsIds.moneyKeysDoneButton));
    await tester.pumpAndSettle();
    expect(byId('${SemanticsIds.moneyKeysItem}.1'), findsNothing);
  });

  testWidgets('a sum: the field holds the result, the pad shows the way', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await press(tester, '2 5 000 + 5 000 × 2');
    expect(amount.text, '35.000');
    expect(find.text('25.000 + 5.000 × 2'), findsOneWidget);
    await press(tester, '÷ 0');
    expect(amount.text, '35.000', reason: 'no number starts with 0');
    await press(tester, 'back back back');
    expect(amount.text, '30.000');
    await press(tester, '− 9 000 000');
    expect(amount.text, '', reason: 'below zero is no amount');
    await tester.longPress(byId('${SemanticsIds.moneyKeysItem}.back'));
    await tester.pump();
    await press(tester, '7');
    expect(amount.text, '7');
    expect(find.textContaining('+'), findsOneWidget, reason: 'only the key');
    await press(tester, '+ 3');
    await press(tester, '=');
    expect(amount.text, '10');
    expect(byId(SemanticsIds.moneyKeysDoneButton), findsOneWidget);
    await press(tester, 'C');
    expect(amount.text, '');
  });

  testWidgets('dollars have a decimal key in place of 000', (tester) async {
    await pump(tester, currency: 'USD');
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(byId('${SemanticsIds.moneyKeysItem}.00'), findsNothing);
    await press(tester, '1 0 . 5 0');
    expect(amount.text, '10,50');
    await press(tester, '÷ 4');
    expect(amount.text, '2,63');
  });

  testWidgets('typing in the middle, and a field below the pad', (
    tester,
  ) async {
    await pump(tester, above: 420);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    final pad = tester.getTopLeft(byId(SemanticsIds.moneyKeysDoneButton)).dy;
    expect(tester.getBottomLeft(find.byType(TextField)).dy, lessThan(pad));
    await press(tester, '1 2 3 4');
    amount.selection = const TextSelection.collapsed(offset: 1);
    await press(tester, '9');
    expect(amount.text, '19.234');
    // Behind the mark: the digit goes, not only the mark.
    amount.selection = const TextSelection.collapsed(offset: 3);
    await press(tester, 'back');
    expect(amount.text, '1.234');
  });
}
