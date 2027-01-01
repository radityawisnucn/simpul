import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/drop_menu.dart';

void main() {
  Future<int?> Function() pump(
    WidgetTester tester, {
    bool still = false,
    Alignment at = Alignment.topLeft,
  }) {
    int? picked;
    return () async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: still),
            child: child!,
          ),
          home: Material(
            child: Align(
              alignment: at,
              child: DropMenu<int>(
                onSelected: (v) => picked = v,
                itemBuilder: (_) => [
                  for (var i = 0; i < 4; i++)
                    PopupMenuItem(value: i, child: Text('item $i')),
                ],
                child: const SizedBox(width: 120, height: 44),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(DropMenu<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('item 2'));
      await tester.pump();
      return picked;
    };
  }

  testWidgets('it fades out as gradually as it came', (tester) async {
    await pump(tester)();
    final seen = <double>[];
    while (find.text('item 2').evaluate().isNotEmpty) {
      seen.add(
        tester
            .widget<FadeTransition>(
              find
                  .ancestor(
                    of: find.text('item 2'),
                    matching: find.byType(FadeTransition),
                  )
                  .first,
            )
            .opacity
            .value,
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(seen.where((o) => o > 0.05 && o < 0.95).length, greaterThan(4));
  });

  testWidgets('with Reduce Motion it is gone at once', (tester) async {
    expect(await pump(tester, still: true)(), 2);
    await tester.pump();
    expect(find.text('item 2'), findsNothing);
  });

  testWidgets('at the bottom of the screen it opens upwards', (tester) async {
    await pump(tester, at: Alignment.bottomRight)();
    final box = tester.getRect(find.byType(DropMenu<int>));
    expect(tester.getRect(find.text('item 3')).bottom, lessThan(box.top));
    await tester.pumpAndSettle();
  });
}
