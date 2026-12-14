import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/otp_field.dart';
import 'package:simpul/core/design/simpul_theme.dart';

Widget _host(TextEditingController controller, {double textScale = 1}) =>
    MaterialApp(
      theme: simpulTheme(Brightness.light),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(
          body: OtpField(controller: controller, label: 'Kode'),
        ),
      ),
    );

Finder _box(int index) => find.byKey(ValueKey('otpBox$index'));

String _digit(WidgetTester tester, int index) => tester
    .widget<Text>(find.descendant(of: _box(index), matching: find.byType(Text)))
    .data!;

void main() {
  testWidgets('six boxes show the typed digits and ignore letters', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_host(controller));

    await tester.enterText(find.byType(TextField), '0a1b2');
    await tester.pump();

    expect(controller.text, '012');
    expect(
      [for (var i = 0; i < 6; i++) _digit(tester, i)],
      ['0', '1', '2', '', '', ''],
    );
    expect(_box(6), findsNothing);

    await tester.enterText(find.byType(TextField), '123 456 789');
    await tester.pump();

    expect(controller.text, '123456');
    expect(_digit(tester, 5), '6');
  });

  testWidgets('boxes fit a narrow screen with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = TextEditingController(text: '888888');
    addTearDown(controller.dispose);

    await tester.pumpWidget(_host(controller, textScale: 2));

    expect(tester.takeException(), isNull);
    expect(tester.getRect(_box(0)).left, greaterThanOrEqualTo(0));
    expect(tester.getRect(_box(5)).right, lessThanOrEqualTo(320));
  });
}
