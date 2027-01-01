import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/nav_bar.dart';
import 'package:simpul/core/semantics_ids.dart';

import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_speech.dart';
import '../support/pump_app.dart';

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the bar switches tabs and Add opens above them', (tester) async {
    await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());

    await _tap(tester, SemanticsIds.navGoalsTab);
    expect(byId(SemanticsIds.goalsEmptyText), findsOneWidget);

    await _tap(tester, SemanticsIds.navAddButton);

    await _tap(tester, SemanticsIds.addMenuManualItem);

    expect(byId(SemanticsIds.addBackButton), findsOneWidget);
    await _tap(tester, SemanticsIds.addBackButton);
    expect(byId(SemanticsIds.goalsEmptyText), findsOneWidget);

    await _tap(tester, SemanticsIds.navHomeTab);
    expect(byId(SemanticsIds.goalsEmptyText), findsNothing);
  });

  for (final (kind, field) in [
    ('bill', SemanticsIds.billFormNameInput),
    ('asset', SemanticsIds.wealthFormNameInput),
  ]) {
    testWidgets('the form leads to a new $kind, also without a Wallet', (
      tester,
    ) async {
      await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());

      await _tap(tester, SemanticsIds.navAddButton);

      await _tap(tester, SemanticsIds.addMenuManualItem);
      await _tap(tester, SemanticsIds.addKindButton);
      await _tap(tester, '${SemanticsIds.addKindItem}.$kind');
      expect(byId(field), findsOneWidget);

      // One step back, to what was being recorded.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(byId(field), findsNothing);
      expect(byId(SemanticsIds.addKindButton), findsOneWidget);
    });
  }

  testWidgets('the card of Add starts with what the page is about', (
    tester,
  ) async {
    await signedIn(tester);
    Future<String?> here() async {
      await _tap(tester, SemanticsIds.navAddButton);
      final found = byId(SemanticsIds.addMenuHereItem);
      final label = found.evaluate().isEmpty
          ? null
          : tester.getSemantics(found).label;
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      return label;
    }

    expect(await here(), isNull);
    await _tap(tester, SemanticsIds.navWalletTab);
    expect(await here(), 'Wallet baru');
    await _tap(tester, SemanticsIds.walletKindsButton);
    await _tap(tester, '${SemanticsIds.walletKindsButton}.other');
    expect(await here(), 'Kartu member baru');
    await _tap(tester, SemanticsIds.navGoalsTab);
    expect(await here(), 'Target baru');

    await _tap(tester, SemanticsIds.navAddButton);
    await _tap(tester, SemanticsIds.addMenuHereItem);
    expect(byId(SemanticsIds.targetNameInput), findsOneWidget);
  });

  testWidgets('the bead is under Add while its card is open', (tester) async {
    await signedIn(tester, speech: FakeSpeech());
    double bead() => tester
        .getCenter(
          find.descendant(
            of: find.byType(AnimatedPositioned),
            matching: find.byType(DecoratedBox),
          ),
        )
        .dx;
    final home = bead();
    await _tap(tester, SemanticsIds.navAddButton);
    expect(
      bead(),
      closeTo(tester.getCenter(byId(SemanticsIds.navAddButton)).dx, 1),
    );
    // Recording first, the rest under a line.
    double y(Finder f) => tester.getCenter(f).dy;
    final line = y(
      find.descendant(
        of: find.byType(IntrinsicWidth),
        matching: find.byType(Divider),
      ),
    );
    for (final id in [
      SemanticsIds.addMenuManualItem,
      SemanticsIds.addMenuQuickItem,
      SemanticsIds.addMenuVoiceItem,
    ]) {
      expect(y(byId(id)), lessThan(line), reason: id);
    }
    for (final id in [
      SemanticsIds.addMenuBillItem,
      SemanticsIds.addMenuAssetItem,
    ]) {
      expect(y(byId(id)), greaterThan(line), reason: id);
    }
    await tester.tapAt(const Offset(200, 60));
    await tester.pumpAndSettle();
    expect(bead(), closeTo(home, 1));
  });

  testWidgets('Add opens its card first; beside it or back closes it', (
    tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
    for (final close in [
      () => tester.tapAt(const Offset(200, 60)),
      () => tester.binding.handlePopRoute(),
    ]) {
      await _tap(tester, SemanticsIds.navAddButton);
      expect(byId(SemanticsIds.addMenuBillItem), findsOneWidget);
      expect(byId(SemanticsIds.addSaveButton), findsNothing);
      await close();
      await tester.pumpAndSettle();
      expect(byId(SemanticsIds.addMenuBillItem), findsNothing);
    }
    await _tap(tester, SemanticsIds.navAddButton);
    await _tap(tester, SemanticsIds.addMenuBillItem);
    expect(byId(SemanticsIds.billFormNameInput), findsOneWidget);
  });

  for (final (size, height) in const [
    (Size(320, 568), 54.1),
    (Size(390, 844), 67.0),
    (Size(440, 956), 76.1),
  ]) {
    testWidgets('the bar fills a phone of ${size.width}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
      final bar = tester.getRect(find.byType(SimpulNavBar));
      expect(bar.width, size.width - 24);
      expect(bar.height, closeTo(height, 0.2));
      final place = tester.getRect(byId(SemanticsIds.navAddButton));
      expect(place.shortestSide, greaterThanOrEqualTo(44));
    });
  }

  testWidgets('the bead slides to the tab that was picked', (tester) async {
    await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
    double bead() => tester
        .getCenter(
          find.descendant(
            of: find.byType(AnimatedPositioned),
            matching: find.byType(DecoratedBox),
          ),
        )
        .dx;
    double tab(String id) => tester.getCenter(byId(id)).dx;

    expect(bead(), closeTo(tab(SemanticsIds.navHomeTab), 1));
    await tester.tap(byId(SemanticsIds.navGoalsTab));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(bead(), greaterThan(tab(SemanticsIds.navHomeTab) + 5));
    expect(bead(), lessThan(tab(SemanticsIds.navGoalsTab) - 5));
    await tester.pumpAndSettle();
    expect(bead(), closeTo(tab(SemanticsIds.navGoalsTab), 1));
  });
}
