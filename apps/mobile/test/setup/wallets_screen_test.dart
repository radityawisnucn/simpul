import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';
import 'package:simpul/features/setup/presentation/pockets_screen.dart';
import 'package:simpul/features/setup/presentation/setup_controller.dart';
import 'package:simpul/features/setup/presentation/wallets_screen.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

ProviderContainer _container(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(WalletsScreen, skipOffstage: false)),
);

SetupDraft _draft(WidgetTester tester) =>
    _container(tester).read(setupControllerProvider);

void _apply(WidgetTester tester, SetupDraft Function(SetupDraft d) change) =>
    _container(tester).read(setupControllerProvider.notifier).apply(change);

Future<void> _tap(WidgetTester tester, String id) async {
  // A focused field scrolls to its caret on the next frame; let it first.
  await tester.pumpAndSettle();
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester) async {
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(isOnboarded: false),
  );
  await _tap(tester, SemanticsIds.setupNextButton);
}

Future<void> _pick(WidgetTester tester, String code) async {
  await _tap(
    tester,
    _draft(tester).wallets.isEmpty
        ? SemanticsIds.setupWalletAddButton
        : SemanticsIds.setupWalletMoreButton,
  );
  await _tap(tester, '${SemanticsIds.setupInstitutionItem}.$code');
}

Future<void> _save(WidgetTester tester) =>
    _tap(tester, SemanticsIds.setupWalletSaveButton);

Future<void> _add(
  WidgetTester tester,
  String code, {
  String? name,
  String? balance,
}) async {
  await _pick(tester, code);
  if (name != null) {
    await enter(tester, SemanticsIds.setupWalletNameInput, name);
  }
  if (balance != null) {
    await enter(tester, SemanticsIds.setupWalletBalanceInput, balance);
  }
  await _save(tester);
}

String _text(WidgetTester tester, String id) => tester
    .widget<TextField>(
      find.descendant(of: byId(id), matching: find.byType(TextField)),
    )
    .controller!
    .text;

SwitchListTile _budgetSwitch(WidgetTester tester) => tester.widget(
  find.descendant(
    of: byId(SemanticsIds.setupWalletBudgetedToggle),
    matching: find.byType(SwitchListTile),
  ),
);

SetupWallet _wallet(String id, {String name = 'Utama', int balance = 0}) =>
    SetupWallet(
      id: id,
      name: name,
      institutionCode: 'bca',
      institutionName: 'BCA',
      type: WalletType.bank,
      currency: 'IDR',
      budgeted: true,
      balanceMinor: balance,
    );

void main() {
  testWidgets('empty step 2 offers to add, and goes back to step 1', (
    tester,
  ) async {
    await _open(tester);

    expect(find.text('Wallet yang kamu pakai'), findsOneWidget);
    expect(
      find.text(
        'Tambahkan semua sekarang. Mulai dari yang paling sering dipakai.',
      ),
      findsOneWidget,
    );
    expect(byId(SemanticsIds.setupNextButton), findsNothing);

    await _tap(tester, SemanticsIds.setupWalletAddButton);
    expect(find.text('Pilih wallet'), findsOneWidget);
    await _tap(tester, SemanticsIds.setupSheetCloseButton);
    expect(find.text('Pilih wallet'), findsNothing);

    await _tap(tester, SemanticsIds.setupBackButton);
    expect(byId('${SemanticsIds.setupPickItem}.goals'), findsOneWidget);
  });

  testWidgets('a common wallet opens its details at once', (tester) async {
    await _open(tester);
    await _tap(tester, '${SemanticsIds.setupWalletQuickItem}.gopay');
    expect(find.text('Pilih wallet'), findsNothing);
    expect(byId(SemanticsIds.setupWalletSaveButton), findsOneWidget);
    // Back leads to all the others.
    await _tap(tester, SemanticsIds.setupSheetBackButton);
    expect(find.text('Pilih wallet'), findsOneWidget);
  });

  testWidgets('adding a wallet puts it in the draft and the list', (
    tester,
  ) async {
    await _open(tester);
    await _pick(tester, 'jago');
    await enter(tester, SemanticsIds.setupWalletBalanceInput, '3250000');
    expect(_text(tester, SemanticsIds.setupWalletBalanceInput), '3.250.000');
    await _save(tester);

    final wallet = _draft(tester).wallets.single;
    expect(wallet.name, 'Utama');
    expect(wallet.institutionCode, 'jago');
    expect(wallet.institutionName, 'Jago');
    expect(wallet.type, WalletType.bank);
    expect(wallet.currency, 'IDR');
    expect(wallet.budgeted, isTrue);
    expect(wallet.balanceMinor, 3250000);
    expect(
      textIn('${SemanticsIds.setupWalletTotalText}.IDR', 'Rp 3.250.000'),
      findsOneWidget,
    );
    expect(find.text('1 wallet'), findsOneWidget);

    await _tap(tester, SemanticsIds.setupNextButton);
    expect(find.byType(PocketsScreen), findsOneWidget);
  });

  testWidgets('dollars alone take Budgets; beside rupiah one question asks', (
    tester,
  ) async {
    await _open(tester);
    await _pick(tester, 'bca');
    await _tap(tester, SemanticsIds.setupWalletCurrencyButton);
    expect(_budgetSwitch(tester).value, isTrue);
    await enter(tester, SemanticsIds.setupWalletBalanceInput, '12,50');
    await _save(tester);
    final dollars = _draft(tester).wallets.single;
    expect((dollars.currency, dollars.balanceMinor), ('USD', 1250));
    expect(_draft(tester).currency, 'USD');
    expect(byId(SemanticsIds.setupCurrencyButton), findsNothing);

    await _add(tester, 'gopay', balance: '1000');
    expect(_draft(tester).currency, 'IDR');
    expect(_draft(tester).isBudgeted(dollars), isFalse);
    expect(find.text('Mata uang Budget'), findsOneWidget);
    expect(
      find.text('Wallet USD tetap tercatat, tapi tidak dibagi ke Budget.'),
      findsOneWidget,
    );
    await _tap(tester, SemanticsIds.setupCurrencyButton);
    expect(_draft(tester).currency, 'USD');
    expect(_draft(tester).isBudgeted(dollars), isTrue);
  });

  testWidgets('a dollar Wallet beside rupiah only tracks', (tester) async {
    await _open(tester);
    await _add(tester, 'gopay', balance: '1000');
    await _pick(tester, 'bca');
    await _tap(tester, SemanticsIds.setupWalletCurrencyButton);
    expect(_budgetSwitch(tester).value, isFalse);
    expect(_budgetSwitch(tester).onChanged, isNull);
  });

  testWidgets('switching from USD to IDR drops the cents, not the point', (
    tester,
  ) async {
    await _open(tester);
    await _pick(tester, 'bybit');
    await enter(tester, SemanticsIds.setupWalletBalanceInput, '12,50');
    await _tap(tester, SemanticsIds.setupWalletCurrencyButton);

    expect(_text(tester, SemanticsIds.setupWalletBalanceInput), '12');
  });

  testWidgets('one total per currency', (tester) async {
    await _open(tester);
    await _add(tester, 'bca', balance: '1000');
    await _add(tester, 'bybit', balance: '5');

    expect(
      textIn('${SemanticsIds.setupWalletTotalText}.IDR', 'Rp 1.000'),
      findsOneWidget,
    );
    expect(
      textIn('${SemanticsIds.setupWalletTotalText}.USD', r'US$5,00'),
      findsOneWidget,
    );
    expect(find.text('2 wallet'), findsOneWidget);
  });

  testWidgets('a name is required, unique per institution and balance capped', (
    tester,
  ) async {
    await _open(tester);
    await _add(tester, 'bca');

    await _pick(tester, 'bca');
    await enter(tester, SemanticsIds.setupWalletNameInput, ' uTAMA ');
    await _save(tester);
    expect(find.text('Nama ini sudah dipakai di BCA.'), findsOneWidget);

    await enter(tester, SemanticsIds.setupWalletNameInput, '  ');
    await _save(tester);
    expect(find.text('Wajib diisi.'), findsOneWidget);

    await enter(tester, SemanticsIds.setupWalletNameInput, 'Tabungan');
    // Over the limit is refused as typed: the last valid amount stays.
    await enter(tester, SemanticsIds.setupWalletBalanceInput, '999999999999');
    await enter(tester, SemanticsIds.setupWalletBalanceInput, '1000000000000');
    await _save(tester);
    expect(_draft(tester).wallets.last.balanceMinor, 999999999999);
  });

  testWidgets('the same name is fine at another institution', (tester) async {
    await _open(tester);
    await _add(tester, 'bca');
    await _add(tester, 'bni');

    expect(_draft(tester).wallets, hasLength(2));
  });

  testWidgets('a card reopens the wallet to edit or delete it', (tester) async {
    await _open(tester);
    await _add(tester, 'bca', balance: '2350000');
    final id = _draft(tester).wallets.single.id;

    await _tap(tester, '${SemanticsIds.setupWalletCardItem}.$id');
    expect(_text(tester, SemanticsIds.setupWalletNameInput), 'Utama');
    expect(_text(tester, SemanticsIds.setupWalletBalanceInput), '2.350.000');
    await enter(tester, SemanticsIds.setupWalletNameInput, 'Harian');
    await enter(tester, SemanticsIds.setupWalletBalanceInput, '150000');
    await _save(tester);

    final wallet = _draft(tester).wallets.single;
    expect(wallet.id, id);
    expect(wallet.name, 'Harian');
    expect(wallet.balanceMinor, 150000);

    await _tap(tester, '${SemanticsIds.setupWalletCardItem}.$id');
    await _tap(tester, SemanticsIds.setupWalletDeleteButton);
    expect(_draft(tester).wallets, isEmpty);
    expect(byId(SemanticsIds.setupWalletAddButton), findsOneWidget);
  });

  testWidgets('editing keeps Pockets until the currency changes', (
    tester,
  ) async {
    await _open(tester);
    _apply(
      tester,
      (d) => d.saveWallet(
        _wallet('w', balance: 100).copyWith(
          pockets: const [
            SetupPocket(id: 'p', name: 'Jajan', amountMinor: 100),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _tap(tester, '${SemanticsIds.setupWalletCardItem}.w');
    await enter(tester, SemanticsIds.setupWalletBalanceInput, '200');
    await _save(tester);
    expect(_draft(tester).wallets.single.pockets, hasLength(1));

    await _tap(tester, '${SemanticsIds.setupWalletCardItem}.w');
    await _tap(tester, SemanticsIds.setupWalletCurrencyButton);
    await _save(tester);
    expect(_draft(tester).wallets.single.pockets, isEmpty);
  });

  testWidgets('search and chips filter the institutions', (tester) async {
    Finder item(String code) =>
        byId('${SemanticsIds.setupInstitutionItem}.$code');
    await _open(tester);
    await _tap(tester, SemanticsIds.setupWalletAddButton);

    await enter(tester, SemanticsIds.setupInstitutionSearchInput, 'GOP');
    await tester.pumpAndSettle();
    expect(item('gopay'), findsOneWidget);
    expect(item('bca'), findsNothing);

    await enter(tester, SemanticsIds.setupInstitutionSearchInput, '');
    await _tap(tester, '${SemanticsIds.setupInstitutionFilterItem}.cash');
    expect(item('cash'), findsOneWidget);
    expect(item('gopay'), findsNothing);
  });

  testWidgets('back from the details returns to the institutions', (
    tester,
  ) async {
    await _open(tester);
    await _pick(tester, 'bca');
    await _tap(tester, SemanticsIds.setupSheetBackButton);

    expect(find.text('Pilih wallet'), findsOneWidget);
    await _tap(tester, '${SemanticsIds.setupInstitutionItem}.gopay');
    await _save(tester);
    expect(_draft(tester).wallets.single.type, WalletType.ewallet);
  });

  testWidgets('tiles and cards can be activated by assistive technology', (
    tester,
  ) async {
    await _open(tester);
    await _tap(tester, SemanticsIds.setupWalletAddButton);
    final tile = '${SemanticsIds.setupInstitutionItem}.bca';
    expect(
      tester.getSemantics(byId(tile)),
      isSemantics(label: 'BCA', isButton: true, hasTapAction: true),
    );

    await _tap(tester, tile);
    await _save(tester);
    final card =
        '${SemanticsIds.setupWalletCardItem}.'
        '${_draft(tester).wallets.single.id}';
    expect(
      tester.getSemantics(byId(card)),
      isSemantics(isButton: true, isFocusable: true, hasTapAction: true),
    );
  });

  testWidgets('the 41st account is refused', (tester) async {
    await _open(tester);
    _apply(tester, (d) {
      for (var i = 0; i < maxAccounts; i++) {
        d = d.saveWallet(_wallet('w$i', name: 'W$i'));
      }
      return d;
    });
    await tester.pumpAndSettle();

    await _tap(tester, SemanticsIds.setupWalletMoreButton);

    expect(find.text('Pilih wallet'), findsNothing);
    expect(find.text('Maksimal 40 wallet dan pocket.'), findsOneWidget);
  });

  testWidgets(
    'a small phone with large text and a keyboard does not overflow',
    (tester) async {
      await _open(tester);
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();

      await _pick(tester, 'blu');
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      await enter(tester, SemanticsIds.setupWalletNameInput, 'W' * 50);
      await enter(tester, SemanticsIds.setupWalletBalanceInput, '999999999999');
      await _save(tester);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(_draft(tester).wallets.single.name, 'W' * maxNameLength);

      await _add(tester, 'bybit', balance: '9999999999');
      await tester.ensureVisible(byId(SemanticsIds.setupNextButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('the skin is picked while the wallet is added', (tester) async {
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(isOnboarded: false),
      art: const ['bca-paspor-gpn-blue', 'bca-kk-visa-black'],
    );
    await _tap(tester, SemanticsIds.setupNextButton);
    await _tap(tester, '${SemanticsIds.setupWalletQuickItem}.bca');
    await _tap(tester, SemanticsIds.setupWalletSkinButton);
    await _tap(tester, '${SemanticsIds.cardEditDesignItem}.bca-kk-visa-black');
    await _tap(tester, SemanticsIds.cardEditSaveButton);
    await _save(tester);
    expect(_draft(tester).wallets.single.design, 'bca-kk-visa-black');
  });

  testWidgets('a wallet without card art offers no skin', (tester) async {
    await _open(tester);
    await _tap(tester, '${SemanticsIds.setupWalletQuickItem}.cash');
    expect(byId(SemanticsIds.setupWalletSkinButton), findsNothing);
  });

  testWidgets('only the switch splits a wallet, not its row', (tester) async {
    await _open(tester);
    _apply(tester, (d) => d.saveWallet(_wallet('w1', balance: 1000)));
    await tester.pumpAndSettle();
    await _tap(tester, SemanticsIds.setupNextButton);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PocketsScreen)),
    );
    List<SetupPocket> pockets() =>
        container.read(setupControllerProvider).wallets.single.pockets;

    await tester.tap(find.text('BCA · Utama'));
    await tester.pumpAndSettle();
    expect(pockets(), isEmpty);
    await _tap(tester, '${SemanticsIds.setupPocketSplitToggle}.w1');
    expect(pockets(), hasLength(2));
  });
}
