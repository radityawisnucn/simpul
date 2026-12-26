import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';

Future<void> _fill(WidgetTester tester, String id, String text) async {
  await tester.enterText(
    find.descendant(of: byId(id), matching: find.byType(TextField)),
    text,
  );
  await tester.pump();
}

/// Signed in on the server, in the detail of the Wallet [id].
Future<FakeMoneyRepository> _detail(
  WidgetTester tester, [
  String id = 'a1',
]) async {
  final (money, _) = await signedIn(tester);
  await tapId(tester, SemanticsIds.navWalletTab);
  await tapId(tester, '${SemanticsIds.walletCardItem}.$id');
  await tapId(tester, SemanticsIds.walletMenuButton);
  return money;
}

void main() {
  testWidgets('a Wallet is added from the Wallet tab', (tester) async {
    final (money, _) = await signedIn(tester);
    await tapId(tester, SemanticsIds.navWalletTab);

    await tapId(tester, SemanticsIds.walletAddButton);
    expect(canPress(tester, SemanticsIds.walletFormSaveButton), isFalse);
    await tapId(tester, SemanticsIds.walletFormInstitutionButton);
    await tapId(tester, '${SemanticsIds.walletInstitutionItem}.bca');
    expect(canPress(tester, SemanticsIds.walletFormSaveButton), isFalse);
    await _fill(tester, SemanticsIds.walletFormNameInput, 'Utama');
    await _fill(tester, SemanticsIds.walletFormBalanceInput, '500000');
    expect(canPress(tester, SemanticsIds.walletFormSaveButton), isTrue);
    await tapId(tester, SemanticsIds.walletFormSaveButton);

    expect(money.calls.single.method, 'createWallet');
    expect(money.calls.single.args, {
      'name': 'Utama',
      'type': 'BANK',
      'institutionCode': 'bca',
      'currency': 'IDR',
      'budgeted': true,
      'openingMinor': 500000,
    });
    expect(byId(SemanticsIds.walletFormSaveButton), findsNothing);
  });

  testWidgets('a Wallet with no opening balance sends zero', (tester) async {
    final (money, _) = await signedIn(tester);
    await tapId(tester, SemanticsIds.navWalletTab);
    await tapId(tester, SemanticsIds.walletAddButton);
    await tapId(tester, SemanticsIds.walletFormInstitutionButton);
    await tapId(tester, '${SemanticsIds.walletInstitutionItem}.cash');
    await _fill(tester, SemanticsIds.walletFormNameInput, 'Dompet');
    await tapId(tester, SemanticsIds.walletFormSaveButton);

    expect(money.calls.single.args['openingMinor'], 0);
    expect(money.calls.single.args['type'], 'CASH');
  });

  testWidgets('the balance names its currency and groups the thousands', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    await tapId(tester, SemanticsIds.navWalletTab);
    await tapId(tester, SemanticsIds.walletAddButton);
    await tapId(tester, SemanticsIds.walletFormInstitutionButton);
    await tapId(tester, '${SemanticsIds.walletInstitutionItem}.bca');
    await _fill(tester, SemanticsIds.walletFormNameInput, 'Tabungan USD');
    await _fill(tester, SemanticsIds.walletFormBalanceInput, '1250');
    expect(find.text('1.250'), findsOneWidget);
    expect(find.text('Rp'), findsOneWidget);

    await tapId(tester, SemanticsIds.walletFormCurrencyButton);
    await tapId(tester, '${SemanticsIds.walletFormCurrencyItem}.USD');
    expect(find.text(r'US$'), findsOneWidget);
    await tapId(tester, SemanticsIds.walletFormSaveButton);

    final args = money.calls.single.args;
    expect(args['currency'], 'USD');
    expect(args['openingMinor'], 125000);
    // Budgets take the base currency only (BR-11).
    expect(args['budgeted'], isFalse);
  });

  testWidgets('the Wallet limit says so and the form stays', (tester) async {
    final (money, _) = await signedIn(tester);
    money.journalError = problemError(409, 'LIMIT_REACHED');
    await tapId(tester, SemanticsIds.navWalletTab);
    await tapId(tester, SemanticsIds.walletAddButton);
    await tapId(tester, SemanticsIds.walletFormInstitutionButton);
    await tapId(tester, '${SemanticsIds.walletInstitutionItem}.bca');
    await _fill(tester, SemanticsIds.walletFormNameInput, 'Utama');
    await tapId(tester, SemanticsIds.walletFormSaveButton);

    expect(errorText(tester), 'Batas jumlah Wallet tercapai.');
    expect(byId(SemanticsIds.walletFormSaveButton), findsOneWidget);
  });

  testWidgets('the sample cannot add a Wallet', (tester) async {
    await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
    ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(sampleDataProvider.notifier).use();
    await tester.pumpAndSettle();
    await tapId(tester, SemanticsIds.navWalletTab);

    expect(byId(SemanticsIds.walletAddButton), findsNothing);
  });

  testWidgets('a Pocket is added to the Wallet', (tester) async {
    final money = await _detail(tester);

    await tapId(tester, SemanticsIds.walletPocketButton);
    await _fill(tester, SemanticsIds.walletNameInput, 'Harian');
    await tapId(tester, SemanticsIds.walletDialogSaveButton);

    expect(money.calls.single.method, 'createPocket');
    expect(money.calls.single.args, {'walletId': 'a1', 'name': 'Harian'});
  });

  testWidgets('a Wallet is renamed', (tester) async {
    final money = await _detail(tester);

    await tapId(tester, SemanticsIds.walletRenameButton);
    await _fill(tester, SemanticsIds.walletNameInput, 'Baru');
    await tapId(tester, SemanticsIds.walletDialogSaveButton);

    expect(money.calls.single.method, 'renameAccount');
    expect(money.calls.single.args, {'id': 'a1', 'name': 'Baru'});
  });

  testWidgets('an empty name sends nothing', (tester) async {
    final money = await _detail(tester);

    await tapId(tester, SemanticsIds.walletRenameButton);
    await _fill(tester, SemanticsIds.walletNameInput, '  ');
    await tapId(tester, SemanticsIds.walletDialogSaveButton);

    expect(money.calls, isEmpty);
    expect(byId(SemanticsIds.walletNameInput), findsOneWidget);
  });

  testWidgets('the balance is adjusted to the real one', (tester) async {
    final money = await _detail(tester);

    await tapId(tester, SemanticsIds.walletAdjustButton);
    await _fill(tester, SemanticsIds.walletBalanceInput, '450000');
    await tapId(tester, SemanticsIds.walletDialogSaveButton);

    expect(money.calls.single.method, 'adjustAccount');
    expect(money.calls.single.args, {
      'accountId': 'a1',
      'balanceMinor': 450000,
    });
  });

  testWidgets('a Wallet with Pockets cannot be adjusted as a whole', (
    tester,
  ) async {
    await _detail(tester, 'w2');

    expect(byId(SemanticsIds.walletPocketButton), findsOneWidget);
    expect(byId(SemanticsIds.walletAdjustButton), findsNothing);
  });

  testWidgets('archiving asks first, then archives and leaves', (tester) async {
    final money = await _detail(tester);

    await tapId(tester, SemanticsIds.walletArchiveButton);
    await tapId(tester, SemanticsIds.walletArchiveCancelButton);
    expect(money.calls, isEmpty);

    await tapId(tester, SemanticsIds.walletMenuButton);
    await tapId(tester, SemanticsIds.walletArchiveButton);
    await tapId(tester, SemanticsIds.walletArchiveConfirmButton);

    expect(money.calls.single.method, 'archiveAccount');
    expect(byId(SemanticsIds.walletDetailBackButton), findsNothing);
  });

  testWidgets('a Wallet that still holds money says so', (tester) async {
    final money = await _detail(tester);
    money.journalError = problemError(409, 'ACCOUNT_NOT_EMPTY');

    await tapId(tester, SemanticsIds.walletArchiveButton);
    await tapId(tester, SemanticsIds.walletArchiveConfirmButton);

    expect(
      errorText(tester),
      'Saldo atau Budget di Wallet ini belum kosong. '
      'Pindahkan dulu, lalu coba lagi.',
    );
    expect(byId(SemanticsIds.walletDetailBackButton), findsOneWidget);
  });

  testWidgets('the sample offers no changes to a Wallet', (tester) async {
    await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
    ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(sampleDataProvider.notifier).use();
    await tester.pumpAndSettle();
    await tapId(tester, SemanticsIds.navWalletTab);
    await tapId(tester, '${SemanticsIds.walletCardItem}.s1');

    expect(byId(SemanticsIds.walletDetailBackButton), findsOneWidget);
    expect(byId(SemanticsIds.walletArchiveButton), findsNothing);
  });
}
