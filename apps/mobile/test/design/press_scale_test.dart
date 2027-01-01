import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/motion.dart';

Future<double> _pressed(WidgetTester tester, {required bool still}) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: child!,
      ),
      home: Material(
        child: Center(
          child: PressScale(
            child: InkWell(
              onTap: () {},
              child: const SizedBox.square(dimension: 100),
            ),
          ),
        ),
      ),
    ),
  );
  final finger = await tester.startGesture(
    tester.getCenter(find.byType(PressScale)),
  );
  await tester.pumpAndSettle();
  final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;
  await finger.moveBy(const Offset(0, 40));
  await tester.pumpAndSettle();
  expect(
    tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
    1,
    reason: 'scrolling is not pressing',
  );
  await finger.up();
  return scale;
}

void main() {
  testWidgets('a press gives way to 0.97', (tester) async {
    expect(await _pressed(tester, still: false), 0.97);
  });

  testWidgets('with Reduce Motion nothing shrinks', (tester) async {
    expect(await _pressed(tester, still: true), 1);
  });
}
