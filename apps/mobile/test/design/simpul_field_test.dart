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

  testWidgets('label on top, value from the left', (tester) async {
    final controller = TextEditingController(text: '5');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _host(SimpulField(label: 'Harga', prefix: 'Rp', controller: controller)),
    );
    final label = tester.getRect(find.text('Harga'));
    final value = tester.getRect(find.byType(EditableText));
    final box = tester.getRect(find.byType(TextField));
    expect(label.top, greaterThanOrEqualTo(box.top));
    expect(label.bottom, lessThanOrEqualTo(value.top + 1));
    expect(label.left, closeTo(box.left + 16, 5));
    expect(find.text('Rp '), findsOneWidget);
  });
}
