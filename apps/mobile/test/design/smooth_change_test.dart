import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/smooth_change.dart';

void main() {
  Future<void> show(WidgetTester tester, String amount, {bool still = false}) =>
      tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                height: 20,
                child: SmoothChange(amount, child: Text(amount)),
              ),
            ),
          ),
        ),
      );

  testWidgets('the old amount fades out while the new one comes', (
    tester,
  ) async {
    await show(tester, 'Rp 7.540.000');
    expect(tester.hasRunningAnimations, isFalse);
    await show(tester, r'US$464,00');
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('Rp 7.540.000'), findsOneWidget);
    expect(find.text(r'US$464,00'), findsOneWidget);
    // Only the new one is read.
    expect(find.bySemanticsLabel('Rp 7.540.000'), findsNothing);
    expect(find.bySemanticsLabel(r'US$464,00'), findsOneWidget);
    await tester.pumpAndSettle(
      const Duration(milliseconds: 16),
      EnginePhase.sendSemanticsUpdate,
      const Duration(milliseconds: 400),
    );
    expect(find.text('Rp 7.540.000'), findsNothing);
    expect(
      tester.getTopLeft(find.text(r'US$464,00')),
      Offset.zero,
      reason: 'it ends where it belongs',
    );
  });

  testWidgets('with reduced motion it is there at once', (tester) async {
    await show(tester, 'Rp 1', still: true);
    await show(tester, 'Rp 2', still: true);
    expect(find.text('Rp 1'), findsNothing);
    expect(find.text('Rp 2'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('hiding or showing amounts never fades digits', (tester) async {
    await show(tester, 'Rp 7.540.000');
    await show(tester, 'Rp ••••');
    expect(find.text('Rp 7.540.000'), findsNothing);
    await show(tester, r'US$ ••••');
    expect(find.text('Rp ••••'), findsNothing);
    await show(tester, r'US$464,00');
    expect(find.text(r'US$ ••••'), findsNothing);
  });

  testWidgets('hiding in the middle of a change drops the digits too', (
    tester,
  ) async {
    await show(tester, 'Rp 7.540.000');
    await show(tester, r'US$464,00');
    await tester.pump(const Duration(milliseconds: 80));
    await show(tester, r'US$ ••••');
    expect(find.text('Rp 7.540.000'), findsNothing);
    expect(find.text(r'US$464,00'), findsNothing);
  });
}
