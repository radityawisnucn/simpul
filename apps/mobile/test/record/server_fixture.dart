import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/core/speech.dart';
import 'package:simpul/features/fx/data/fx_repository.dart';
import 'package:simpul/features/money/data/money_repository.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import 'package:simpul/features/wealth/data/wealth_repository.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';

const _makan = BudgetView(
  id: 'e1',
  name: 'Makan',
  remainingMinor: 300000,
  limitMinor: 300000,
);

/// A Wallet without Pockets (a1), one with two Pockets (w2: p1, p2) and a
/// tracking Wallet (t1).
const serverView = MoneyView(
  currency: 'IDR',
  freeFundsId: 'ff',
  freeFundsMinor: 400000,
  budgets: [_makan],
  wallets: [
    WalletView(
      id: 'a1',
      institutionCode: 'jago',
      institutionName: 'Jago',
      name: 'Utama',
      currency: 'IDR',
      budgeted: true,
      balanceMinor: 500000,
      freeFundsMinor: 200000,
      budgets: [_makan],
    ),
    WalletView(
      id: 'w2',
      institutionCode: 'bca',
      institutionName: 'BCA',
      name: 'Tabungan',
      currency: 'IDR',
      budgeted: true,
      balanceMinor: 500000,
      freeFundsMinor: 0,
      pockets: [
        PocketView(
          id: 'p1',
          name: 'Harian',
          balanceMinor: 400000,
          freeFundsMinor: 100000,
          budgets: [_makan],
        ),
        PocketView(
          id: 'p2',
          name: 'Belanja',
          balanceMinor: 100000,
          freeFundsMinor: 100000,
        ),
      ],
    ),
    WalletView(
      id: 't1',
      institutionCode: 'cash',
      institutionName: 'Tunai',
      name: 'Dompet',
      currency: 'IDR',
      budgeted: false,
      balanceMinor: 50000,
      freeFundsMinor: 0,
    ),
  ],
);

/// [serverView] with a tracking Wallet in dollars (usd1, US$100,00).
final fxServerView = serverView.copyWith(
  wallets: [
    ...serverView.wallets,
    const WalletView(
      id: 'usd1',
      institutionCode: 'wise',
      institutionName: 'Wise',
      name: 'Dolar',
      currency: 'USD',
      budgeted: false,
      balanceMinor: 10000,
      freeFundsMinor: 0,
    ),
  ],
);

/// Signed in and onboarded on [serverView]; [before] runs before the
/// first frame settles (e.g. to pick the sample). [activity] is what the
/// server's history answers.
Future<(FakeMoneyRepository, ProviderContainer)> signedIn(
  WidgetTester tester, {
  void Function(ProviderContainer)? before,
  List<ActivityRecord> activity = const [],
  MoneyView? view,
  FxRepository? fx,
  List<JournalCategory> catalog = const [],
  Object? catalogError,
  SpeechInput? speech,
  WealthRepository? wealth,
  List<String> art = const [],
}) async {
  final money =
      FakeMoneyRepository((view ?? serverView).copyWith(activity: activity))
        ..catalog = catalog
        ..catalogError = catalogError;
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    money: money,
    fx: fx,
    speech: speech,
    wealth: wealth,
    art: art,
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  before?.call(container);
  await tester.pumpAndSettle();
  return (money, container);
}

bool canPress(WidgetTester tester, String id) => tester
    .widgetList(
      find.descendant(
        of: byId(id),
        matching: find.byWidgetPredicate(
          (w) => w is FilledButton || w is IconButton,
        ),
      ),
    )
    .any(
      (w) => switch (w) {
        FilledButton(:final onPressed) => onPressed != null,
        IconButton(:final onPressed) => onPressed != null,
        _ => false,
      },
    );

/// Taps [id] without settling: a save in flight keeps a spinner going.
Future<void> tapNow(WidgetTester tester, String id) async {
  await tester.tap(byId(id));
  await tester.pump();
}

String errorText(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(
        of: byId(SemanticsIds.addErrorText),
        matching: find.byType(Text),
      ),
    )
    .data!;
