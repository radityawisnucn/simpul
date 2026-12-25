import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/phone_frame.dart';

Future<void> _pump(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: PhoneFrame(
        child: Builder(
          builder: (context) => Text(
            'seen ${MediaQuery.sizeOf(context).width.round()}',
            textDirection: TextDirection.ltr,
          ),
        ),
      ),
    ),
  );
}

void main() {
  // Spec 12.1: above 600 px the app is a 430 px column on a neutral background.
  testWidgets('a wide screen gets a centred 430 px column', (tester) async {
    await _pump(tester, const Size(1280, 800));

    final box = tester.getRect(find.byType(SizedBox).last);
    expect(box.width, 430);
    expect(box.center.dx, 640);
    // What the app inside measures is the column, not the window.
    expect(find.text('seen 430'), findsOneWidget);
  });

  testWidgets('a phone-sized screen is left alone', (tester) async {
    await _pump(tester, const Size(400, 800));

    expect(find.text('seen 400'), findsOneWidget);
    expect(find.byType(PhoneFrame), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(PhoneFrame),
        matching: find.byType(ColoredBox),
      ),
      findsNothing,
    );
  });

  testWidgets('600 px is still a phone, 601 px is not', (tester) async {
    await _pump(tester, const Size(600, 800));
    expect(find.text('seen 600'), findsOneWidget);

    await _pump(tester, const Size(601, 800));
    await tester.pump();
    expect(find.text('seen 430'), findsOneWidget);
  });

  testWidgets('an unreported home indicator gets room, a reported one or an '
      'open keyboard is left alone', (tester) async {
    Future<double> bottom({double padding = 0, double keyboard = 0}) async {
      late double seen;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: const Size(390, 844),
            padding: EdgeInsets.only(bottom: padding),
            viewInsets: EdgeInsets.only(bottom: keyboard),
          ),
          child: PhoneFrame(
            bottomInset: 24,
            child: Builder(
              builder: (context) {
                seen = MediaQuery.paddingOf(context).bottom;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      return seen;
    }

    expect(await bottom(), 24);
    expect(await bottom(padding: 34), 34);
    expect(await bottom(keyboard: 300), 0);
  });
}
