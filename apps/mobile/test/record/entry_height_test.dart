import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/record/presentation/categories.dart';
import 'package:simpul/features/record/presentation/entry_parts.dart';

import '../support/pump_app.dart';
import 'record_robot.dart';
import 'server_fixture.dart';

/// The app's own type: the test font is wider and would wrap the pills.
Future<void> _realType() async {
  final font = FontLoader('PlusJakartaSans');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final file = File('assets/fonts/PlusJakartaSans-$weight.ttf');
    font.addFont(file.readAsBytes().then((b) => ByteData.sublistView(b)));
  }
  await font.load();
}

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
      await tapId(tester, SemanticsIds.addMenuManualItem);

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
      expect(save.right, closeTo(first.right - 14, 3), reason: 'top right');
      expect(save.top, lessThan(first.top + 90));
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

  testWidgets('it is pulled up to fill the screen, back, and away', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(440, 956)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await signedIn(tester);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    double top() => tester.getTopLeft(byId(SemanticsIds.sheetPullButton)).dy;
    final open = top();
    expect(open, greaterThan(150));

    await tester.fling(
      byId(SemanticsIds.sheetPullButton),
      const Offset(0, -200),
      1200,
    );
    await tester.pumpAndSettle();
    expect(top(), lessThan(5));
    await tapId(tester, SemanticsIds.sheetPullButton);
    expect(top(), closeTo(open, 1));
    await tester.fling(
      byId(SemanticsIds.sheetPullButton),
      const Offset(0, 200),
      1200,
    );
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.addSaveButton), findsNothing);
  });

  testWidgets('it opens with the whole keypad in sight, below every category', (
    tester,
  ) async {
    await tester.runAsync(_realType);
    for (final size in const [Size(393, 852), Size(402, 874), Size(440, 956)]) {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1
        ..padding = const FakeViewPadding(top: 59, bottom: 34)
        ..viewPadding = const FakeViewPadding(top: 59, bottom: 34);
      addTearDown(tester.view.reset);
      await signedIn(
        tester,
        catalog: [
          for (final whole in expenseCategories.keys)
            for (final code in [whole, ...partsOfCategory(whole)])
              (id: code, code: code, income: false),
        ],
      );
      await tapId(tester, SemanticsIds.navAddButton);
      // Without the robot, which would scroll the keypad into sight.
      await tester.tap(byId(SemanticsIds.addMenuManualItem));
      await tester.pumpAndSettle();
      double keypad() =>
          tester.getRect(byId('${SemanticsIds.addKeyItem}.0')).bottom;
      expect(keypad(), lessThanOrEqualTo(size.height - 34), reason: '$size');
      // The parts of a category do not push it out.
      await tester.tap(byId('${SemanticsIds.addCategoryOption}.food_drinks'));
      await tester.pumpAndSettle();
      expect(
        byId('${SemanticsIds.addCategoryOption}.food_drinks.delivery'),
        findsOneWidget,
      );
      expect(keypad(), lessThanOrEqualTo(size.height - 34), reason: 'parts');
      await tester.pumpWidget(const SizedBox());
    }
  });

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
