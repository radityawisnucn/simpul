import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../support/fake_auth_repository.dart';
import 'record_robot.dart';
import 'server_fixture.dart';

Future<void> _open(WidgetTester tester) async {
  await tapId(tester, SemanticsIds.navAddButton);
  await tapId(tester, SemanticsIds.addMenuManualItem);
  await tapId(tester, SemanticsIds.addKindButton);
  await tapId(tester, '${SemanticsIds.addKindItem}.transfer');
}

void main() {
  testWidgets('a move to a Pocket posts an account transfer', (tester) async {
    final (money, _) = await signedIn(tester);
    await _open(tester);
    await type(tester, '100 000');
    await tapId(tester, SemanticsIds.transferReviewButton);
    expect(money.calls, isEmpty);
    await swipeId(tester, SemanticsIds.transferConfirmButton);

    expect(money.calls.single.method, 'transferAccounts');
    // Dana Bebas on the target is named, so the server does not pick (BR-14).
    expect(money.calls.single.args, {
      'fromAccountId': 'a1',
      'fromBudgetId': null,
      'toAccountId': 'p1',
      'toBudgetId': 'ff',
      'amountMinor': 100000,
      'note': null,
    });
    expect(money.loads, 2);
  });

  testWidgets('the same Budget follows to the other account', (tester) async {
    final (money, _) = await signedIn(tester);
    await _open(tester);
    await tapId(tester, SemanticsIds.transferFromBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');
    await type(tester, '10 000');
    await tapId(tester, SemanticsIds.transferReviewButton);
    await swipeId(tester, SemanticsIds.transferConfirmButton);

    expect(money.calls.single.args['fromBudgetId'], 'e1');
    expect(money.calls.single.args['toBudgetId'], 'e1');
  });

  testWidgets('inside one account it posts a Budget transfer', (tester) async {
    final (money, _) = await signedIn(tester);
    await _open(tester);
    await tapId(tester, SemanticsIds.transferToAccountButton);
    await tapId(tester, '${SemanticsIds.addAccountOption}.a1');
    await tapId(tester, SemanticsIds.transferToBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');
    await type(tester, '20 000');
    await tapId(tester, SemanticsIds.transferReviewButton);
    await swipeId(tester, SemanticsIds.transferConfirmButton);

    expect(money.calls.single.method, 'transferBudgets');
    expect(money.calls.single.args, {
      'accountId': 'a1',
      'fromBudgetId': 'ff',
      'toBudgetId': 'e1',
      'amountMinor': 20000,
      'note': null,
    });
  });

  testWidgets('a tracking target gets no Budget', (tester) async {
    final (money, _) = await signedIn(tester);
    await _open(tester);
    await tapId(tester, SemanticsIds.transferToAccountButton);
    await tapId(tester, '${SemanticsIds.addAccountOption}.t1');
    await type(tester, '1 000');
    await tapId(tester, SemanticsIds.transferReviewButton);
    await swipeId(tester, SemanticsIds.transferConfirmButton);

    expect(money.calls.single.args['toAccountId'], 't1');
    expect(money.calls.single.args['toBudgetId'], isNull);
  });

  testWidgets('a refused transfer stays on the review with a message', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    await _open(tester);
    await type(tester, '100 000');
    await tapId(tester, SemanticsIds.transferReviewButton);
    for (final (code, text) in [
      ('SAME_SOURCE_AND_TARGET', 'Asal dan tujuan sama.'),
      ('CURRENCY_MISMATCH', 'Beda mata uang belum bisa dipindahkan.'),
    ]) {
      money.journalError = problemError(400, code);
      await swipeId(tester, SemanticsIds.transferConfirmButton);
      expect(errorText(tester), text, reason: code);
    }
    expect(money.calls, hasLength(2));
    expect(money.calls[1].key, money.calls[0].key);
    // The knob is back at the start, ready for another try.
    money.journalError = null;
    await swipeId(tester, SemanticsIds.transferConfirmButton);
    expect(money.calls, hasLength(3));
  });

  testWidgets('sample mode posts nothing to the API', (tester) async {
    final (money, container) = await signedIn(
      tester,
      before: (c) => c.read(sampleDataProvider.notifier).use(),
    );
    await _open(tester);
    await type(tester, '1 000');
    await tapId(tester, SemanticsIds.transferReviewButton);
    await swipeId(tester, SemanticsIds.transferConfirmButton);

    expect(money.calls, isEmpty);
    expect(container.read(journalProvider), hasLength(1));
  });
}
