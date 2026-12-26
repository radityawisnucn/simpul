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

/// Signed in on the server, in the management of Pocket p1 of Wallet w2.
Future<FakeMoneyRepository> _pocket(WidgetTester tester) async {
  final (money, _) = await signedIn(tester);
  await tapId(tester, SemanticsIds.navWalletTab);
  await tapId(tester, '${SemanticsIds.walletCardItem}.w2');
  await tapId(tester, '${SemanticsIds.walletPocketItem}.p1');
  return money;
}

Future<void> _rename(WidgetTester tester, String name) async {
  await tapId(tester, SemanticsIds.pocketRenameButton);
  await _fill(tester, SemanticsIds.walletNameInput, name);
  await tapId(tester, SemanticsIds.walletDialogSaveButton);
}

void main() {
  testWidgets('a Pocket row opens its management', (tester) async {
    await _pocket(tester);

    expect(byId(SemanticsIds.pocketBackButton), findsOneWidget);
    expect(find.text('Harian'), findsWidgets);
    // On the sheet, and on the Wallet's under it.
    expect(find.text('Makan'), findsNWidgets(2));
  });

  testWidgets('a Pocket is renamed', (tester) async {
    final money = await _pocket(tester);
    await _rename(tester, 'Mingguan');

    expect(money.calls.single.method, 'renameAccount');
    expect(money.calls.single.args, {'id': 'p1', 'name': 'Mingguan'});
    expect(byId(SemanticsIds.pocketBackButton), findsOneWidget);
  });

  testWidgets('a Pocket balance is adjusted to the real one', (tester) async {
    final money = await _pocket(tester);

    await tapId(tester, SemanticsIds.pocketAdjustButton);
    await _fill(tester, SemanticsIds.walletBalanceInput, '350000');
    await tapId(tester, SemanticsIds.walletDialogSaveButton);

    expect(money.calls.single.method, 'adjustAccount');
    expect(money.calls.single.args, {
      'accountId': 'p1',
      'balanceMinor': 350000,
    });
  });

  testWidgets('archiving asks first, then archives and returns', (
    tester,
  ) async {
    final money = await _pocket(tester);

    await tapId(tester, SemanticsIds.pocketArchiveButton);
    await tapId(tester, SemanticsIds.walletArchiveCancelButton);
    expect(money.calls, isEmpty);

    await tapId(tester, SemanticsIds.pocketArchiveButton);
    await tapId(tester, SemanticsIds.walletArchiveConfirmButton);

    expect(money.calls.single.method, 'archiveAccount');
    expect(money.calls.single.args, {'id': 'p1'});
    expect(byId(SemanticsIds.pocketBackButton), findsNothing);
    expect(byId(SemanticsIds.walletDetailBackButton), findsOneWidget);
  });

  for (final (code, text) in [
    (
      'ACCOUNT_NOT_EMPTY',
      'Saldo atau Budget di Pocket ini belum kosong. '
          'Pindahkan dulu, lalu coba lagi.',
    ),
    ('NAME_TAKEN', 'Nama ini sudah dipakai.'),
    (
      'VERSION_CONFLICT',
      'Data ini baru diubah di tempat lain. Buka lagi, lalu coba lagi.',
    ),
    ('ARCHIVED', 'Pocket ini sudah diarsipkan. Kembali ke Wallet-nya.'),
    ('NOT_FOUND', 'Pocket ini sudah tidak ada. Kembali ke Wallet-nya.'),
    (
      'VALIDATION_FAILED',
      'Ada isian yang tidak valid. Periksa, lalu coba lagi.',
    ),
  ]) {
    testWidgets('$code says what to do and the screen stays', (tester) async {
      final money = await _pocket(tester);
      money.journalError = problemError(409, code);
      await _rename(tester, 'Baru');

      expect(errorText(tester), text);
      expect(byId(SemanticsIds.pocketBackButton), findsOneWidget);
    });
  }

  testWidgets('a Pocket that is gone sends back to its Wallet', (tester) async {
    final money = await _pocket(tester);
    money.journalError = problemError(404, 'NOT_FOUND');
    money.view = serverView.copyWith(
      wallets: [
        for (final w in serverView.wallets)
          if (w.id == 'w2')
            w.copyWith(
              balanceMinor: w.balanceMinor,
              freeFundsMinor: w.freeFundsMinor,
              pockets: [w.pockets.last],
              budgets: w.budgets,
            )
          else
            w,
      ],
    );
    await _rename(tester, 'Baru');

    expect(byId(SemanticsIds.pocketBackButton), findsNothing);
    expect(byId(SemanticsIds.walletDetailBackButton), findsOneWidget);
  });

  testWidgets('a network failure says to try again', (tester) async {
    final money = await _pocket(tester);
    money.journalError = Exception('offline');
    await tapId(tester, SemanticsIds.pocketArchiveButton);
    await tapId(tester, SemanticsIds.walletArchiveConfirmButton);

    expect(errorText(tester), 'Gagal terhubung ke server. Coba lagi.');
  });

  testWidgets('the sample opens no Pocket management', (tester) async {
    await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
    ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(sampleDataProvider.notifier).use();
    await tester.pumpAndSettle();
    await tapId(tester, SemanticsIds.navWalletTab);
    await tapId(tester, '${SemanticsIds.walletCardItem}.s1');

    expect(byId(SemanticsIds.walletDetailBackButton), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            (w.properties.identifier ?? '').startsWith(
              SemanticsIds.walletPocketItem,
            ),
      ),
      findsNothing,
    );
  });
}
