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
    testWidgets('spending, income and transfer are one height, with the tick '
        'at one place in sight, at $size and text x$scale', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await signedIn(tester);
      await tapId(tester, SemanticsIds.navAddButton);
      await closeCalculator(tester);

      Rect sheet() => tester.getRect(find.byType(BottomSheet));
      Rect button(EntryKind kind) => tester.getRect(
        byId(
          kind == EntryKind.transfer
              ? SemanticsIds.transferReviewButton
              : SemanticsIds.addSaveButton,
        ),
      );
      final first = sheet();
      final save = button(EntryKind.expense);
      expect(save.bottom, lessThanOrEqualTo(size.height));
      // 44 to the eye, 48 to the finger.
      expect(save.size, const Size.square(48));
      for (final kind in [
        EntryKind.transfer,
        EntryKind.income,
        EntryKind.transfer,
        EntryKind.expense,
      ]) {
        await tapId(tester, SemanticsIds.addKindButton);
        await tapId(tester, '${SemanticsIds.addKindItem}.${kind.name}');
        await closeCalculator(tester);
        expect(sheet(), first, reason: kind.name);
        expect(button(kind), save, reason: kind.name);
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
