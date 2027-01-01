import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul/features/budgets/presentation/budget_detail_screen.dart';
import 'package:simpul/features/home/presentation/active_card.dart';
import 'package:simpul/features/home/presentation/home_blocks.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/streak/domain/streak.dart';
import 'package:simpul/features/streak/presentation/streak_provider.dart';

import '../record/record_robot.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';

const _huge = 999999999999;

final _streak = Streak(
  today: DateTime(2026, 12, 28),
  current: 12,
  longest: 12,
  total: 12,
  days: const {},
);

const _view = MoneyView(
  currency: 'IDR',
  freeFundsMinor: _huge,
  budgets: [
    BudgetView(
      id: 'e/1',
      name: 'Makan',
      remainingMinor: _huge,
      limitMinor: _huge,
    ),
  ],
  wallets: [
    WalletView(
      id: 'w1',
      institutionCode: 'jago',
      institutionName: 'Bank Neo Commerce',
      name: 'Tabungan jangka panjang keluarga',
      currency: 'IDR',
      budgeted: true,
      balanceMinor: _huge,
      freeFundsMinor: 0,
      digits: '4821',
      budgets: [
        BudgetView(
          id: 'e/1',
          name: 'Makan',
          remainingMinor: _huge,
          limitMinor: _huge,
        ),
      ],
    ),
    WalletView(
      id: 'w2',
      institutionCode: 'mandiri',
      institutionName: 'Bank Mandiri',
      name: 'Kusumaningrum',
      currency: 'IDR',
      budgeted: true,
      balanceMinor: 1000,
      freeFundsMinor: 1000,
    ),
  ],
);

void _phone(WidgetTester tester, {double width = 320, double scale = 2}) {
  tester.view.physicalSize = Size(width, 640);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _home(
  WidgetTester tester, {
  String name = 'Rani Wulandari Kusumaningrum',
  String? space,
  bool sample = false,
}) => pumpApp(
  tester,
  FakeAuthRepository()
    ..restored = AuthSession(
      accessToken: 'a',
      user: fakeSession(
        displayName: name,
      ).user.rebuild((b) => b.spaceName = space),
    ),
  money: FakeMoneyRepository(_view),
  overrides: [
    streakProvider.overrideWith((ref, month) async => _streak),
    if (sample) ...[
      moneyViewProvider.overrideWithValue(sampleMoneyView),
      serverUserProvider.overrideWithValue(null),
    ],
  ],
);

/// The words in [of] that are drawn over two lines.
List<String> _broken(Finder of) => [
  for (final e
      in find.descendant(of: of, matching: find.byType(RichText)).evaluate())
    if (e.renderObject case final RenderParagraph p)
      for (final w in RegExp(r'\S+').allMatches(p.text.toPlainText()))
        if ({
              for (final b in p.getBoxesForSelection(
                TextSelection(baseOffset: w.start, extentOffset: w.end),
              ))
                b.top.round(),
            }.length >
            1)
          w[0]!,
];

Finder get _header => byId(SemanticsIds.homeAvatarButton);

void main() {
  // The test font is far wider than ours, and here widths are the point.
  setUpAll(() async {
    final font = FontLoader('PlusJakartaSans');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      font.addFont(
        File(
          'assets/fonts/PlusJakartaSans-$weight.ttf',
        ).readAsBytes().then(ByteData.sublistView),
      );
    }
    await font.load();
  });

  testWidgets('at large text the greeting gives way, the mark stays', (
    tester,
  ) async {
    _phone(tester);
    await _home(tester);
    expect(tester.takeException(), isNull);
    expect(byId(SemanticsIds.homeStreakButton), findsOneWidget);
    expect(find.textContaining('Halo'), findsNothing);
    expect(
      find.descendant(of: _header, matching: find.byIcon(Icons.expand_more)),
      findsOneWidget,
    );
  });

  for (final width in [360.0, 390.0, 430.0]) {
    testWidgets('no word of the header is broken at $width', (tester) async {
      _phone(tester, width: width);
      await _home(tester);
      expect(tester.takeException(), isNull);
      expect(_broken(_header), isEmpty);
    });
  }

  testWidgets('at large text the Space keeps its name whole', (tester) async {
    _phone(tester);
    await _home(tester, space: 'Usaha Keluarga Besar');
    expect(tester.takeException(), isNull);
    expect(
      textIn(SemanticsIds.homeAvatarButton, 'Usaha Keluarga Besar'),
      findsOneWidget,
    );
    expect(_broken(_header), isEmpty);
  });

  testWidgets('at large text the sample says so in whole words', (
    tester,
  ) async {
    _phone(tester);
    await _home(tester, sample: true);
    expect(tester.takeException(), isNull);
    expect(find.text('Data contoh'), findsOneWidget);
    expect(_broken(find.widgetWithText(HomeChip, 'Data contoh')), isEmpty);
  });

  testWidgets('at large text the amount of a Wallet is under its name', (
    tester,
  ) async {
    _phone(tester);
    await _home(tester);
    final card = byId(SemanticsIds.homeActiveCardButton);
    final amount = find.descendant(
      of: card,
      matching: find.text('Rp 999.999.999.999'),
    );
    final name = find.descendant(
      of: card,
      matching: find.textContaining('Bank Neo'),
    );
    expect(
      tester.getRect(amount).top,
      greaterThanOrEqualTo(tester.getRect(name).bottom),
    );
    expect(_broken(card), isEmpty);

    await tapId(tester, SemanticsIds.homeActiveCardButton);
    expect(tester.takeException(), isNull);
    expect(find.byType(WalletRow), findsNWidgets(4));
    for (final row in find.byType(WalletRow).evaluate()) {
      expect(_broken(find.byWidget(row.widget)), isEmpty);
    }
  });

  testWidgets('at normal size the greeting and the amount keep their place', (
    tester,
  ) async {
    _phone(tester, width: 390, scale: 1);
    await _home(tester, name: 'Rani');
    expect(textIn(SemanticsIds.homeAvatarButton, 'Halo, Rani'), findsOneWidget);
    final card = byId(SemanticsIds.homeActiveCardButton);
    final amount = tester.getRect(
      find.descendant(of: card, matching: find.text('Rp 999.999.999.999')),
    );
    expect(amount.center.dy, closeTo(tester.getCenter(card).dy, 1));
  });

  testWidgets('at normal size the sample leaves room for the greeting', (
    tester,
  ) async {
    _phone(tester, width: 390, scale: 1);
    await _home(tester, name: 'Rani', sample: true);
    expect(textIn(SemanticsIds.homeAvatarButton, 'Halo, Rani'), findsOneWidget);
    expect(_broken(find.widgetWithText(HomeChip, 'Data contoh')), isEmpty);
  });

  testWidgets('avatar, name and mark are one button that opens the menu', (
    tester,
  ) async {
    _phone(tester, width: 390, scale: 1);
    await _home(tester, name: 'Rani');
    final node = tester.getSemantics(_header);
    expect(node.label, 'Buka menu\nHalo, Rani');
    expect(node.flagsCollection.isButton, isTrue);
    expect(node.childrenCount, 0);
    final box = tester.getRect(_header);
    expect(box.height, greaterThanOrEqualTo(44));

    // On the mark, at the far end from the avatar.
    await tester.tapAt(box.centerRight - const Offset(6, 0));
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.spaceSettingsButton), findsOneWidget);
  });

  testWidgets('a row of the Budget sheet opens its Budget', (tester) async {
    _phone(tester, width: 390, scale: 1);
    await _home(tester);
    await tapId(tester, '${SemanticsIds.homeTile}.budgets');
    final row = byId('${SemanticsIds.homeBudgetItem}.e/1');
    expect(tester.getSize(row).height, greaterThanOrEqualTo(44));
    expect(tester.getSemantics(row).flagsCollection.isButton, isTrue);

    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(row, findsNothing);
    expect(
      tester
          .widget<BudgetDetailScreen>(find.byType(BudgetDetailScreen))
          .budgetKey,
      'e/1',
    );
  });

  testWidgets('and so it does over Overview', (tester) async {
    _phone(tester, width: 390, scale: 1);
    await _home(tester);
    await openPath(tester, '/overview');
    await tapId(tester, SemanticsIds.overviewLeftTile);
    await tapId(tester, '${SemanticsIds.homeBudgetItem}.e/1');
    expect(find.byType(BudgetDetailScreen), findsOneWidget);
    expect(byId(SemanticsIds.overviewLeftTile), findsNothing);
  });
}
