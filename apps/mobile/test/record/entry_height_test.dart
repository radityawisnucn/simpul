import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/record/presentation/entry_parts.dart';

import '../support/pump_app.dart';
import 'record_robot.dart';
import 'server_fixture.dart';

void main() {
  for (final size in const [Size(375, 812), Size(320, 640)]) {
    testWidgets('spending, income and transfer are one height at $size', (
      tester,
    ) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await signedIn(tester);
      await tapId(tester, SemanticsIds.navAddButton);
      await tapId(tester, SemanticsIds.addMenuManualItem);

      Rect sheet() => tester.getRect(find.byType(BottomSheet));
      double keys() =>
          tester.getBottomLeft(byId('${SemanticsIds.addKeyItem}.0')).dy;
      final (first, pad) = (sheet(), keys());
      for (final kind in [
        EntryKind.transfer,
        EntryKind.income,
        EntryKind.transfer,
        EntryKind.expense,
      ]) {
        await tapId(tester, SemanticsIds.addKindButton);
        await tapId(tester, '${SemanticsIds.addKindItem}.${kind.name}');
        expect(sheet(), first, reason: kind.name);
        if (size.height > 800) expect(keys(), closeTo(pad, 1));
      }
    });
  }
}
