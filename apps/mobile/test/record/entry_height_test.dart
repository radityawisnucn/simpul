import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/record/presentation/entry_parts.dart';

import '../support/pump_app.dart';
import 'record_robot.dart';
import 'server_fixture.dart';

void main() {
  for (final (size, scale) in const [
    (Size(375, 812), 1.0),
    (Size(320, 640), 1.0),
    (Size(320, 640), 2.0),
  ]) {
    testWidgets('spending, income and transfer are one height, with the button '
        'at one place in sight, at $size and text x$scale', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await signedIn(tester);
      await tapId(tester, SemanticsIds.navAddButton);

      Rect sheet() => tester.getRect(find.byType(BottomSheet));
      double keys() =>
          tester.getBottomLeft(byId('${SemanticsIds.addKeyItem}.0')).dy;
      Rect button(EntryKind kind) => tester.getRect(
        byId(
          kind == EntryKind.transfer
              ? SemanticsIds.transferReviewButton
              : SemanticsIds.addSaveButton,
        ),
      );
      final (first, pad) = (sheet(), keys());
      final save = button(EntryKind.expense);
      expect(save.bottom, lessThanOrEqualTo(size.height));
      expect(save.width, first.width - 32);
      for (final kind in [
        EntryKind.transfer,
        EntryKind.income,
        EntryKind.transfer,
        EntryKind.expense,
      ]) {
        await tapId(tester, SemanticsIds.addKindButton);
        await tapId(tester, '${SemanticsIds.addKindItem}.${kind.name}');
        expect(sheet(), first, reason: kind.name);
        expect(button(kind), save, reason: kind.name);
        if (size.height > 800) expect(keys(), closeTo(pad, 1));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('on a small phone Review shows what the move does, and a failure '
      'over the swipe', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (money, _) = await signedIn(tester);
    await openPath(tester, '/transfer');
    await type(tester, '25 000');
    // As the sheet opens: at the top.
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, 600),
    );
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.transferReviewButton));
    await tester.pumpAndSettle();

    expect(byId(SemanticsIds.transferReviewButton), findsNothing);
    final swipe = byId(SemanticsIds.transferConfirmButton);
    expect(tester.getRect(swipe).bottom, lessThanOrEqualTo(640));
    expect(tester.getSize(swipe).width, 288);
    expect(
      tester.getRect(find.text('Total dipindahkan')).bottom,
      lessThanOrEqualTo(tester.getRect(swipe).top),
    );

    money.journalError = Exception('no network');
    await tester.dragFrom(
      tester.getTopLeft(swipe) + const Offset(30, 30),
      const Offset(600, 0),
    );
    await tester.pumpAndSettle();
    final failure = byId(SemanticsIds.addErrorText);
    expect(
      tester.getRect(failure).bottom,
      lessThanOrEqualTo(tester.getRect(swipe).top),
    );
    expect(
      find.ancestor(of: failure, matching: find.byType(SingleChildScrollView)),
      findsNothing,
    );
  });
}
