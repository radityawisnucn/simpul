import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/simpul_field.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

Widget _host(Widget child, {double textScale = 1}) => MaterialApp(
  theme: simpulTheme(Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: Scaffold(body: child),
  ),
);

TextField _textField(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField));

void main() {
  testWidgets('a password starts hidden and the eye button shows it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const SimpulField(
          label: 'Kata sandi',
          password: true,
          toggleId: 'x.password.toggle',
        ),
      ),
    );
    expect(_textField(tester).obscureText, isTrue);

    await tester.tap(find.bySemanticsIdentifier('x.password.toggle'));
    await tester.pump();

    expect(_textField(tester).obscureText, isFalse);
  });

  testWidgets('long label, long value and large text do not overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = TextEditingController(
      text: 'a.very.long.address.of.someone@example-company.co.id',
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _host(
        SimpulField(
          label: 'Current password of your account',
          controller: controller,
          error: 'Kata sandi ini terlalu umum. Pilih yang lain.',
        ),
        textScale: 2,
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('a prefix stands right before the value, wherever it ends', (
    tester,
  ) async {
    final controller = TextEditingController(text: '5');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _host(
        SimpulField(label: 'Nominal', controller: controller, prefix: 'Rp'),
      ),
    );
    double gap() =>
        tester.getTopLeft(find.byType(EditableText)).dx -
        tester.getTopRight(find.text('Rp')).dx;
    double end() => tester.getTopRight(find.byType(EditableText)).dx;
    final (first, right) = (gap(), end());
    expect(first, inInclusiveRange(2, 8));

    await tester.enterText(find.byType(TextField), '1.250.000');
    await tester.pump();
    expect(gap(), first);
    expect(end(), right);

    // The whole row types into it, not only the digits.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.tap(find.text('Nominal'));
    await tester.pump();
    expect(_textField(tester).focusNode!.hasFocus, isTrue);
    // One frame, around the row and not around the digits too.
    expect(_textField(tester).decoration!.focusedBorder, InputBorder.none);
  });
}
