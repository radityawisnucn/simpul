import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/sheet.dart';

/// A page with a sheet of [low] pixels, which opens one of [high] pixels.
Future<void> _pump(
  WidgetTester tester, {
  double low = 200,
  double high = 400,
  bool answers = false,
}) async {
  Widget sheet(BuildContext context, String name, double height, Widget body) =>
      SizedBox(
        height: height,
        child: Column(
          children: [
            SheetHeader(
              closeId: '$name.close',
              onClose: () => Navigator.pop(context),
              middle: Text(name),
            ),
            body,
          ],
        ),
      );
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Builder(
        builder: (page) => Scaffold(
          body: TextButton(
            onPressed: () => showSimpulSheet<void>(
              page,
              (first) => sheet(
                first,
                'first',
                low,
                TextButton(
                  onPressed: () => showSimpulSheet<void>(
                    first,
                    (second) =>
                        sheet(second, 'second', high, const Text('body')),
                    answers: answers,
                  ),
                  child: const Text('go on'),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> _goOn(WidgetTester tester) async {
  await tester.tap(find.text('go on'));
  await tester.pumpAndSettle();
}

/// The top of the sheet that holds [text].
double _top(WidgetTester tester, String text) => tester
    .getTopLeft(
      find.ancestor(of: find.text(text), matching: find.byType(BottomSheet)),
    )
    .dy;

bool _shown(WidgetTester tester, String text) => tester
    .widgetList<Opacity>(
      find.ancestor(of: find.text(text), matching: find.byType(Opacity)),
    )
    .every((o) => o.opacity == 1);

void main() {
  testWidgets('a sheet opened from a sheet takes its place and its height', (
    tester,
  ) async {
    await _pump(tester);
    final before = _top(tester, 'first');
    await tester.tap(find.text('go on'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    // In place from the first frame, as high as the one it follows.
    expect(_top(tester, 'second'), closeTo(before, 1));
    expect(_shown(tester, 'second'), isFalse);

    await tester.pump(const Duration(milliseconds: 200));
    expect(_top(tester, 'second'), inExclusiveRange(before - 200, before));
    await tester.pumpAndSettle();
    expect(_top(tester, 'second'), closeTo(before - 200, 1));
    expect(_shown(tester, 'second'), isTrue);
    expect(_shown(tester, 'first'), isFalse);
    // An arrow where there is a way back, a cross where there is not.
    expect(find.byIcon(Icons.chevron_left), findsOneWidget);
  });

  testWidgets('one swipe down closes both', (tester) async {
    await _pump(tester);
    await _goOn(tester);
    await tester.fling(find.text('second'), const Offset(0, 300), 1500);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('open').hitTestable(), findsOneWidget);
  });

  testWidgets('a slow drag that is let go early keeps the sheet', (
    tester,
  ) async {
    await _pump(tester);
    await _goOn(tester);
    final top = _top(tester, 'second');
    final drag = await tester.startGesture(
      tester.getCenter(find.text('second')),
    );
    for (var i = 0; i < 6; i++) {
      await drag.moveBy(const Offset(0, 20));
      await tester.pump(const Duration(milliseconds: 100));
    }
    // It follows the finger, and the first one does not show behind it.
    expect(_top(tester, 'second'), greaterThan(top + 60));
    expect(_shown(tester, 'first'), isFalse);
    await drag.up();
    await tester.pumpAndSettle();
    expect(_top(tester, 'second'), closeTo(top, 1));
  });

  testWidgets('a tap outside closes both', (tester) async {
    await _pump(tester);
    await _goOn(tester);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('the arrow and the system back go back one step', (tester) async {
    await _pump(tester);
    final before = _top(tester, 'first');
    for (final back in [
      () => tester.tap(find.byIcon(Icons.chevron_left)),
      () => tester.binding.handlePopRoute(),
    ]) {
      await _goOn(tester);
      await back();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      // It does not slide away: it shrinks where it is.
      expect(_top(tester, 'second'), lessThan(before));
      await tester.pumpAndSettle();
      expect(find.text('second'), findsNothing);
      expect(_shown(tester, 'first'), isTrue);
      expect(_top(tester, 'first'), closeTo(before, 1));
    }
  });

  testWidgets('a lower sheet shrinks the one it follows', (tester) async {
    await _pump(tester, low: 400, high: 200);
    final before = _top(tester, 'first');
    await _goOn(tester);
    expect(_top(tester, 'second'), closeTo(before + 200, 1));
  });

  testWidgets('swiping away a sheet that answers goes back to the asker', (
    tester,
  ) async {
    await _pump(tester, answers: true);
    await _goOn(tester);
    await tester.fling(find.text('second'), const Offset(0, 300), 1500);
    await tester.pumpAndSettle();
    expect(find.text('second'), findsNothing);
    expect(_shown(tester, 'first'), isTrue);
    expect(find.text('go on').hitTestable(), findsOneWidget);
  });
}
