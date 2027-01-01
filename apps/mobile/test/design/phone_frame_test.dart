import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/phone_frame.dart';
import 'package:simpul/core/semantics_ids.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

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
  // Spec 12.1: above 440 px the app is a 440 px column on a neutral background.
  testWidgets('a wide screen gets a centred 440 px column', (tester) async {
    await _pump(tester, const Size(1280, 800));

    final box = tester.getRect(find.byType(SizedBox).last);
    expect(box.width, 440);
    expect(box.center.dx, 640);
    // What the app inside measures is the column, not the window.
    expect(find.text('seen 440'), findsOneWidget);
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

  testWidgets('one pixel over the column is no longer a phone', (tester) async {
    await _pump(tester, const Size(440, 800));
    expect(
      find.descendant(
        of: find.byType(PhoneFrame),
        matching: find.byType(ColoredBox),
      ),
      findsNothing,
    );

    await _pump(tester, const Size(441, 800));
    await tester.pump();
    expect(find.text('seen 440'), findsOneWidget);
  });

  testWidgets('the tab bar is no wider than the column in a wide window', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(560, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());

    final home = tester.getCenter(byId(SemanticsIds.navHomeTab));
    final goals = tester.getCenter(byId(SemanticsIds.navGoalsTab));
    expect(goals.dx - home.dx, closeTo(268 * 416 / 328, 1));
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
