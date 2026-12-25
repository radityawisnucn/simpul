import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/wealth/domain/asset.dart' show FxStamp;

import '../support/fake_auth_repository.dart';
import '../support/fake_fx_repository.dart';
import '../support/pump_app.dart' show byId;
import 'record_robot.dart';
import 'server_fixture.dart';

final _rate = FxStamp(
  rate: '16250',
  rateDate: DateTime(2026, 12, 18),
  stale: false,
);

/// Opens the transfer form with the Wallet in dollars as the target.
Future<void> _open(WidgetTester tester) async {
  await tapId(tester, SemanticsIds.navAddButton);
  await tapId(tester, SemanticsIds.addMenuManualItem);
  await tapId(tester, SemanticsIds.addKindButton);
  await tapId(tester, '${SemanticsIds.addKindItem}.transfer');
  await tapId(tester, SemanticsIds.transferToAccountButton);
  await tapId(tester, '${SemanticsIds.addAccountOption}.usd1');
}

Future<void> _review(WidgetTester tester) =>
    tapId(tester, SemanticsIds.transferReviewButton);

Future<void> _confirm(WidgetTester tester) =>
    tapId(tester, SemanticsIds.transferConfirmButton);

void main() {
  testWidgets('posts transferFx with both amounts and no Budget', (
    tester,
  ) async {
    final (money, container) = await signedIn(
      tester,
      view: fxServerView,
      fx: FakeFxRepository(_rate),
    );
    await _open(tester);
    await type(tester, '81 250');
    await _review(tester);
    expect(money.calls, isEmpty);
    await _confirm(tester);

    final row = container.read(sessionActivityProvider).single;
    expect(row.kind, ActivityKind.transferCurrencies);
    expect((row.amountMinor, row.currency), (81250, 'IDR'));
    expect((row.amountInMinor, row.currencyIn), (500, 'USD'));

    final call = money.calls.single;
    expect(call.method, 'transferFx');
    expect(call.args, {
      'fromAccountId': 'a1',
      'fromBudgetId': null,
      'toAccountId': 'usd1',
      'toBudgetId': null,
      'amountOutMinor': 81250,
      'amountInMinor': 500,
      'note': null,
    });
    expect(call.key, isNotEmpty);
    expect(money.loads, 2);
  });

  testWidgets('a retry sends the same key, a new amount a new one', (
    tester,
  ) async {
    final (money, _) = await signedIn(
      tester,
      view: fxServerView,
      fx: FakeFxRepository(_rate),
    );
    await _open(tester);
    await type(tester, '81 250');
    await _review(tester);
    money.journalError = problemError(500, 'INTERNAL');
    await _confirm(tester);
    money.journalError = problemError(500, 'INTERNAL');
    await _confirm(tester);
    expect(money.calls, hasLength(2));
    expect(money.calls[1].key, money.calls[0].key);
    expect(money.calls[1].at, money.calls[0].at);
    expect(money.calls[1].args, money.calls[0].args);

    // Back to the form, a different amount received: another attempt.
    await tapId(tester, SemanticsIds.addBackButton);
    await tapId(tester, SemanticsIds.transferAmountInButton);
    await type(tester, '510');
    await _review(tester);
    money.journalError = null;
    await _confirm(tester);
    expect(money.calls[2].args['amountInMinor'], 510);
    expect(money.calls[2].key, isNot(money.calls[0].key));
  });

  testWidgets('with no rate stored the amount received is typed', (
    tester,
  ) async {
    final (money, _) = await signedIn(
      tester,
      view: fxServerView,
      fx: FakeFxRepository(null),
    );
    await _open(tester);
    await type(tester, '81 250');
    await tapId(tester, SemanticsIds.transferAmountInButton);
    await type(tester, '500');
    await _review(tester);
    await _confirm(tester);

    expect(money.calls.single.args['amountInMinor'], 500);
  });

  testWidgets('a failed rate lookup is the same as no rate', (tester) async {
    final (_, _) = await signedIn(
      tester,
      view: fxServerView,
      fx: FakeFxRepository(null)..error = problemError(500, 'INTERNAL'),
    );
    await _open(tester);
    await type(tester, '81 250');

    expect(byId(SemanticsIds.transferHintText), findsOneWidget);
    expect(canPress(tester, SemanticsIds.transferReviewButton), isFalse);
  });

  testWidgets('a deviation the server finds is said after saving', (
    tester,
  ) async {
    final (money, _) = await signedIn(
      tester,
      view: fxServerView,
      fx: FakeFxRepository(_rate),
    );
    money.fxDeviation = true;
    await _open(tester);
    await type(tester, '81 250');
    await _review(tester);
    await _confirm(tester);

    expect(
      find.textContaining('lebih dari 5% dari kurs acuan'),
      findsOneWidget,
    );
  });

  testWidgets('not enough in the Wallet shows the funds message', (
    tester,
  ) async {
    final (money, _) = await signedIn(
      tester,
      view: fxServerView,
      fx: FakeFxRepository(_rate),
    );
    await _open(tester);
    await type(tester, '81 250');
    await _review(tester);
    money.journalError = problemError(409, 'INSUFFICIENT_FUNDS');
    await _confirm(tester);

    expect(
      errorText(tester),
      'Saldo Wallet tidak cukup. Kecilkan nominal, lalu coba lagi.',
    );
  });
}
