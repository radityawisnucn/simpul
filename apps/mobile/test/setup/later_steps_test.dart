import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/home/presentation/home_screen.dart';
import 'package:simpul/features/setup/data/onboarding_repository.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';
import 'package:simpul/features/setup/presentation/setup_controller.dart';
import 'package:simpul/features/setup/presentation/done_screen.dart';
import 'package:simpul/features/setup/presentation/wallets_screen.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_onboarding_repository.dart';
import '../record/record_robot.dart' show isSelected;
import '../support/pump_app.dart';

late ProviderContainer _container;

SetupDraft _draft() => _container.read(setupControllerProvider);

SetupWallet _wallet(
  String id, {
  String institution = 'Jago',
  String name = 'Utama',
  int balance = 3250000,
  bool budgeted = true,
  String currency = 'IDR',
  List<SetupPocket> pockets = const [],
}) => SetupWallet(
  id: id,
  name: name,
  institutionCode: institution.toLowerCase(),
  institutionName: institution,
  type: WalletType.bank,
  currency: currency,
  budgeted: budgeted,
  balanceMinor: balance,
  pockets: pockets,
);

const _split = [
  SetupPocket(id: 'p1', name: 'Harian', amountMinor: 1250000),
  SetupPocket(id: 'p2', name: 'Tabungan', amountMinor: 2000000),
];

SetupBudget _budget(String id, String leaf, String name, int amount) =>
    SetupBudget(
      id: id,
      leafId: leaf,
      name: name,
      kind: BudgetKind.limit,
      amountMinor: amount,
    );

/// Signs in a new user, fills the draft and opens [path].
Future<void> _open(
  WidgetTester tester,
  String path, [
  SetupDraft Function(SetupDraft d)? change,
]) async {
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(isOnboarded: false),
    overrides: [
      onboardingRepositoryProvider.overrideWithValue(
        FakeOnboardingRepository(),
      ),
    ],
  );
  _container = ProviderScope.containerOf(
    tester.element(byId(SemanticsIds.setupNextButton)),
  );
  if (change != null) {
    _container.read(setupControllerProvider.notifier).apply(change);
  }
  await _go(tester, path);
}

Future<void> _go(WidgetTester tester, String path) async {
  _container.read(routerProvider).go(path);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String id) async {
  // A focused field scrolls to its caret on the next frame; let it first.
  await tester.pumpAndSettle();
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String id, String text) async {
  await enter(tester, id, text);
  await tester.pumpAndSettle();
}

String _value(WidgetTester tester, String id) => tester
    .widget<TextField>(
      find.descendant(of: byId(id), matching: find.byType(TextField)),
    )
    .controller!
    .text;

bool _canContinue(WidgetTester tester) =>
    tester
        .widget<FilledButton>(
          find.descendant(
            of: byId(SemanticsIds.setupNextButton),
            matching: find.byType(FilledButton),
          ),
        )
        .onPressed !=
    null;

String _split1(String walletId) =>
    '${SemanticsIds.setupPocketSplitToggle}.$walletId';
String _pocketName(String id) => '${SemanticsIds.setupPocketNameInput}.$id';
String _pocketAmount(String id) => '${SemanticsIds.setupPocketAmountInput}.$id';
String _preset(String key) => '${SemanticsIds.setupBudgetPresetItem}.$key';
String _leaf(String id) => '${SemanticsIds.setupBudgetLeafItem}.$id';

void main() {
  testWidgets('without wallets the later steps go back to step 2', (
    tester,
  ) async {
    await _open(tester, '/setup/income');
    for (final step in ['pockets', 'budgets', 'review', 'done']) {
      await _go(tester, '/setup/$step');
      expect(find.byType(WalletsScreen), findsOneWidget, reason: step);
    }
  });

  testWidgets('the daily pocket goes down as the others go up', (tester) async {
    await _open(tester, '/setup/pockets', (d) => d.saveWallet(_wallet('w')));
    expect(find.text('Bagi wallet jadi pocket?'), findsOneWidget);
    expect(find.text('Satu pocket. Bisa dibagi nanti.'), findsOneWidget);
    expect(_canContinue(tester), isTrue);

    await _tap(tester, _split1('w'));
    final pockets = _draft().wallets.single.pockets;
    expect(pockets.map((p) => (p.name, p.amountMinor)), [
      ('Harian', 3250000),
      ('Tabungan', 0),
    ]);
    final [daily, savings] = [for (final p in pockets) p.id];
    final rest = '${SemanticsIds.setupPocketRestText}.$daily';
    expect(byId(_pocketAmount(daily)), findsNothing);
    expect(textIn(rest, 'Rp 3.250.000'), findsOneWidget);
    expect(_canContinue(tester), isTrue);

    await _type(tester, _pocketAmount(savings), '2000000');
    expect(textIn(rest, 'Rp 1.250.000'), findsOneWidget);
    expect(_canContinue(tester), isTrue);

    await _type(tester, _pocketAmount(savings), '3750000');
    expect(find.text('Kelebihan Rp 500.000.'), findsOneWidget);
    expect(_canContinue(tester), isFalse);

    await _type(tester, _pocketAmount(savings), '3250000');
    expect(_draft().wallets.single.pockets.first.amountMinor, 0);
    expect(_canContinue(tester), isTrue);

    await _tap(tester, SemanticsIds.setupNextButton);
    expect(find.text('Kapan kamu gajian?'), findsOneWidget);
  });

  testWidgets('pocket names are required and unique in the wallet', (
    tester,
  ) async {
    await _open(
      tester,
      '/setup/pockets',
      (d) => d.saveWallet(_wallet('w', pockets: _split)),
    );

    await _type(tester, _pocketName('p2'), ' hARIAN ');
    expect(find.text('Nama pocket sudah dipakai.'), findsWidgets);
    expect(_canContinue(tester), isFalse);

    await _type(tester, _pocketName('p2'), '  ');
    expect(find.text('Wajib diisi.'), findsOneWidget);
    expect(_canContinue(tester), isFalse);

    await _type(tester, _pocketName('p2'), 'N' * 50);
    expect(_draft().wallets.single.pockets.last.name, 'N' * maxNameLength);
    expect(_canContinue(tester), isTrue);
  });

  testWidgets('pockets can be added, removed and switched off', (tester) async {
    await _open(
      tester,
      '/setup/pockets',
      (d) => d.saveWallet(_wallet('w', pockets: _split)),
    );
    final remove = '${SemanticsIds.setupPocketRemoveButton}.p2';
    expect(byId(remove), findsNothing);

    await _tap(tester, '${SemanticsIds.setupPocketAddButton}.w');
    expect(_draft().wallets.single.pockets.map((p) => p.name), [
      'Harian',
      'Tabungan',
      'Pocket 3',
    ]);

    // The first holds what is left, so it stays.
    expect(byId('${SemanticsIds.setupPocketRemoveButton}.p1'), findsNothing);
    await _tap(tester, remove);
    expect(
      _draft().wallets.single.pockets.map((p) => (p.name, p.amountMinor)),
      [('Harian', 3250000), ('Pocket 3', 0)],
    );

    await _tap(tester, _split1('w'));
    expect(_draft().wallets.single.pockets, isEmpty);
    expect(find.text('Satu pocket. Bisa dibagi nanti.'), findsOneWidget);
  });

  testWidgets('pockets count toward the 40 accounts', (tester) async {
    await _open(tester, '/setup/pockets', (d) {
      for (var i = 0; i < maxAccounts - 1; i++) {
        d = d.saveWallet(_wallet('w$i', name: 'W$i'));
      }
      return d;
    });

    await _tap(tester, _split1('w0'));

    expect(_draft().accountCount, maxAccounts - 1);
    expect(find.text('Maksimal 40 wallet dan pocket.'), findsOneWidget);
  });

  testWidgets('retyping a pocket amount keeps budgets that still fit', (
    tester,
  ) async {
    await _open(
      tester,
      '/setup/pockets',
      (d) => d
          .saveWallet(_wallet('w', pockets: _split))
          .saveBudget(_budget('b', 'p1', 'Makan', 620000))
          .saveBudget(_budget('c', 'p2', 'Transport', 100)),
    );

    // Halfway through typing the amount is too small for the budget.
    await _type(tester, _pocketAmount('p2'), '1');
    await _type(tester, _pocketAmount('p2'), '2000000');
    await _tap(tester, SemanticsIds.setupNextButton);
    expect(_draft().budgets.map((b) => b.id), ['b', 'c']);

    await _go(tester, '/setup/pockets');
    await _tap(tester, _split1('w'));
    await _tap(tester, SemanticsIds.setupNextButton);
    // Turning the split off moves them to the Wallet, none is lost.
    expect(_draft().budgets.map((b) => (b.id, b.leafId)), [
      ('b', 'w'),
      ('c', 'w'),
    ]);
  });

  testWidgets('a budget cannot take more than is left', (tester) async {
    await _open(
      tester,
      '/setup/budgets',
      (d) => d.saveWallet(_wallet('w', balance: 1000000)),
    );
    const free = SemanticsIds.setupFreeFundsText;
    const amount = SemanticsIds.setupBudgetAmountInput;
    const save = SemanticsIds.setupBudgetSaveButton;
    expect(find.text('Untuk apa uangnya?'), findsOneWidget);
    expect(find.text('Dana Bebas di Jago · Utama'), findsOneWidget);
    expect(textIn(free, 'Rp 1.000.000'), findsOneWidget);
    expect(
      tester.getSemantics(byId(_preset('food'))),
      isSemantics(isButton: true, hasTapAction: true),
    );

    await _tap(tester, _preset('food'));
    await _type(tester, amount, '1000001');
    await _tap(tester, save);
    expect(find.text('Hanya tersisa Rp 1.000.000.'), findsOneWidget);
    expect(_draft().budgets, isEmpty);

    await _type(tester, amount, '0');
    await _tap(tester, save);
    expect(find.text('Wajib diisi.'), findsOneWidget);

    await _type(tester, amount, '620000');
    await _tap(tester, save);
    expect(textIn(free, 'Rp 380.000'), findsOneWidget);
    expect(textIn(_preset('food'), 'Rp 620.000'), findsOneWidget);
    expect(
      tester.getSemantics(byId(_preset('food'))),
      isSemantics(isSelected: true),
    );

    // Editing may use the amount the budget already holds.
    await _tap(tester, _preset('food'));
    expect(_value(tester, amount), '620.000');
    await _type(tester, amount, '1000000');
    await _tap(tester, save);
    expect(_draft().budgets.single.amountMinor, 1000000);
    expect(textIn(free, 'Rp 0'), findsOneWidget);

    await _tap(tester, _preset('food'));
    await _tap(tester, SemanticsIds.setupBudgetRemoveButton);
    expect(_draft().budgets, isEmpty);
    expect(textIn(free, 'Rp 1.000.000'), findsOneWidget);
  });

  testWidgets('a part of a category names its Budget', (tester) async {
    await _open(
      tester,
      '/setup/budgets',
      (d) => d.saveWallet(_wallet('w', balance: 1000000)),
    );
    const save = SemanticsIds.setupBudgetSaveButton;
    String part(String code) => '${SemanticsIds.setupBudgetPartItem}.$code';

    await _tap(tester, _preset('food'));
    await _tap(tester, part('food_drinks.coffee_snacks'));
    await _type(tester, SemanticsIds.setupBudgetAmountInput, '200000');
    await _tap(tester, save);
    await _tap(tester, _preset('food'));
    await _type(tester, SemanticsIds.setupBudgetAmountInput, '500000');
    await _tap(tester, save);
    expect(_draft().budgets.map((b) => (b.name, b.category, b.icon)), [
      ('Kopi & jajan', 'food_drinks.coffee_snacks', 'local_cafe'),
      ('Makan', 'food_drinks', 'restaurant'),
    ]);

    // Its own card; another part takes the name along.
    final coffee = _draft().budgets.first.id;
    await _tap(tester, '${SemanticsIds.setupBudgetCustomItem}.$coffee');
    await _tap(tester, part('food_drinks.delivery'));
    await _tap(tester, save);
    expect(
      _draft().budgets.where((b) => b.id == coffee).single.name,
      'Pesan antar',
    );
  });

  testWidgets('a bill has a day and a custom budget a name', (tester) async {
    await _open(
      tester,
      '/setup/budgets',
      (d) => d.saveWallet(_wallet('w', pockets: _split)),
    );
    const save = SemanticsIds.setupBudgetSaveButton;
    String day(int d) => '${SemanticsIds.setupItemDayItem}.$d';
    const name = SemanticsIds.setupBudgetNameInput;
    const amount = SemanticsIds.setupBudgetAmountInput;

    await _tap(tester, _leaf('p2'));
    expect(find.text('Dana Bebas di Jago · Tabungan'), findsOneWidget);

    await _tap(tester, _preset('internet'));
    expect(isSelected(tester, day(5)), isTrue);
    await _type(tester, amount, '350000');
    await _tap(tester, day(20));
    await _tap(tester, save);
    final bill = _draft().budgets.single;
    expect(
      (bill.leafId, bill.name, bill.kind, bill.amountMinor, bill.dueDay),
      ('p2', 'Internet', BudgetKind.bill, 350000, 20),
    );
    expect(find.text('Tagihan, tiap tgl 20'), findsOneWidget);

    await _tap(tester, SemanticsIds.setupBudgetAddButton);
    await _type(tester, amount, '1000');
    await _tap(tester, save);
    expect(find.text('Wajib diisi.'), findsOneWidget);
    await _type(tester, name, 'makan');
    await _tap(tester, save);
    expect(find.text('Nama ini sudah dipakai.'), findsOneWidget);
    // The server's Free Funds envelope already has this name (NAME_TAKEN).
    await _type(tester, name, 'dana BEBAS');
    await _tap(tester, save);
    expect(find.text('Nama ini sudah dipakai.'), findsOneWidget);
    await _type(tester, name, 'Kos');
    await _tap(tester, save);
    final custom = _draft().budgets.last;
    expect((custom.name, custom.kind), ('Kos', BudgetKind.limit));
    expect(
      textIn('${SemanticsIds.setupBudgetCustomItem}.${custom.id}', 'Rp 1.000'),
      findsOneWidget,
    );

    // The other pocket has its own budgets.
    await _tap(tester, _leaf('p1'));
    expect(find.text('Kos'), findsNothing);
  });

  testWidgets('tracking wallets alone have nothing to budget', (tester) async {
    await _open(
      tester,
      '/setup/budgets',
      (d) => d.saveWallet(_wallet('w', budgeted: false)),
    );
    expect(
      find.text('Belum ada wallet yang masuk budget. Lanjut saja.'),
      findsOneWidget,
    );
    await _tap(tester, SemanticsIds.setupNextButton);
    expect(find.text('Ini struktur uangmu'), findsOneWidget);
  });

  testWidgets('the review shows the tree', (tester) async {
    await _open(
      tester,
      '/setup/review',
      (d) => d
          .saveWallet(_wallet('w', pockets: _split))
          .saveWallet(
            _wallet('b', institution: 'BCA', name: 'Gaji', balance: 2350000),
          )
          .saveWallet(
            _wallet(
              'x',
              institution: 'Bybit',
              balance: 500,
              currency: 'USD',
              budgeted: false,
            ),
          )
          .saveBudget(_budget('m', 'p1', 'Makan', 620000)),
    );

    for (final text in [
      'Total aset',
      'Rp 5.600.000',
      r'US$5,00',
      'Jago · Utama',
      'Pocket Harian',
      'Makan',
      'Rp 620.000',
      'Rp 630.000',
      'Pocket Tabungan',
      'BCA · Gaji',
      'Bybit · Utama',
      'Bisa diubah kapan saja dari tab Wallet.',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
    expect(find.text('tanpa pocket'), findsNWidgets(2));
    // Harian, Tabungan and BCA are budgeted; Bybit only tracks.
    expect(find.text('Dana Bebas'), findsNWidgets(3));

    await _tap(tester, SemanticsIds.setupReviewAddWalletButton);
    expect(find.byType(WalletsScreen), findsOneWidget);
    await _go(tester, '/setup/review');
    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    expect(find.byType(DoneScreen), findsOneWidget);
  });

  testWidgets('done sums up and Masuk ke Home lands on Home', (tester) async {
    await _open(
      tester,
      '/setup/done',
      (d) => d
          .saveWallet(_wallet('w', pockets: _split))
          .saveWallet(_wallet('b', institution: 'BCA', balance: 2350000))
          .saveBudget(_budget('m', 'p1', 'Makan', 620000)),
    );

    for (final text in [
      '2 wallet, Total aset Rp 5.600.000',
      '2 pocket',
      '1 budget',
      'Dana Bebas Rp 4.980.000',
    ]) {
      expect(find.textContaining(text), findsOneWidget, reason: text);
    }

    await _tap(tester, SemanticsIds.setupDoneHomeButton);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('a small phone with large text does not overflow', (
    tester,
  ) async {
    const max = 999999999999;
    final long = 'W' * maxNameLength;
    await _open(
      tester,
      '/setup/income',
      (d) => d
          .saveWallet(
            _wallet(
              'w',
              institution: 'blu by BCA Digital',
              name: long,
              balance: max,
              pockets: [
                SetupPocket(id: 'p1', name: long, amountMinor: max),
                const SetupPocket(id: 'p2', name: 'Tabungan', amountMinor: 0),
                const SetupPocket(id: 'p3', name: 'Jajan', amountMinor: 0),
              ],
            ),
          )
          .saveWallet(_wallet('b', name: long, balance: max))
          .saveBudget(_budget('m', 'p1', long, max ~/ 2))
          .saveBudget(_budget('n', 'p1', 'Makan', max ~/ 2)),
    );
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    Future<void> reach(String id) async {
      await tester.ensureVisible(byId(id));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: id);
    }

    await _go(tester, '/setup/pockets');
    expect(tester.takeException(), isNull);
    await reach(SemanticsIds.setupNextButton);

    await _go(tester, '/setup/budgets');
    expect(tester.takeException(), isNull);
    await _tap(tester, SemanticsIds.setupBudgetAddButton);
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    await _type(tester, SemanticsIds.setupBudgetNameInput, long);
    await _type(tester, SemanticsIds.setupBudgetAmountInput, '$max');
    await _tap(tester, SemanticsIds.setupBudgetSaveButton);
    expect(tester.takeException(), isNull);
    await _tap(tester, SemanticsIds.setupSheetCloseButton);
    tester.view.resetViewInsets();
    await reach(SemanticsIds.setupNextButton);

    await _go(tester, '/setup/review');
    expect(tester.takeException(), isNull);
    await reach(SemanticsIds.setupReviewAddWalletButton);

    await _go(tester, '/setup/done');
    expect(tester.takeException(), isNull);
    await reach(SemanticsIds.setupDoneHomeButton);
  });
}
