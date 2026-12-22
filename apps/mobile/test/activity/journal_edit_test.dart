import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/l10n/gen/app_localizations_id.dart';
import 'package:simpul_api/simpul_api.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/money_fixtures.dart';
import '../support/pump_app.dart';

final _l10n = AppLocalizationsId();

/// Forty days back: its whole month is in the past, so any day of it can be
/// picked.
final _at = DateTime.now().subtract(const Duration(days: 40));

JournalDetail _detail(
  String type,
  List<Map<String, Object?>> postings, {
  String? reversedAt,
  DateTime? at,
}) => standardSerializers.deserializeWith(
  JournalDetail.serializer,
  journalDetailJson(
    'j1',
    type,
    postings,
    at: (at ?? _at).toUtc().toIso8601String(),
    note: 'Kopi',
    reversedAt: reversedAt,
  ),
)!;

/// The journal's detail, opened from Activity; [edit] opens its form.
Future<FakeMoneyRepository> _open(
  WidgetTester tester,
  JournalDetail detail, {
  MoneyView? view,
  bool edit = true,
}) async {
  final (money, _) = await signedIn(
    tester,
    view: view,
    activity: [
      ActivityRecord(
        kind: ActivityKind.expense,
        from: (
          place: (walletId: 'a1', pocket: null, budget: 'e1'),
          account: 'Jago · Utama',
          budget: 'Makan',
          budgeted: true,
        ),
        amountMinor: 25000,
        currency: 'IDR',
        occurredAt: _at,
        journalId: 'j1',
      ),
    ],
  );
  money.journals['j1'] = detail;
  await tapId(tester, SemanticsIds.navActivityTab);
  await tapId(tester, '${SemanticsIds.activityJournalItem}.j1');
  if (edit) await tapId(tester, SemanticsIds.journalEditButton);
  return money;
}

String _text(WidgetTester tester, String id) => tester
    .widget<Text>(
      find.descendant(of: byId(id), matching: find.byType(Text)).first,
    )
    .data!;

Future<void> _save(WidgetTester tester) =>
    tapId(tester, SemanticsIds.journalEditSaveButton);

final _expense = _detail('EXPENSE', [postingJson('a1', 'e1', -25000)]);
final _income = _detail('INCOME', [postingJson('a1', 'ff', 25000)]);
final _budgets = _detail('ENVELOPE_TRANSFER', [
  postingJson('a1', 'e1', -1000),
  postingJson('a1', 'ff', 1000),
]);
final _wallets = _detail('ACCOUNT_TRANSFER', [
  postingJson('a1', 'e1', -1000),
  postingJson('p1', 'ff', 1000),
]);

GoRouter _router(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first));

String _path(WidgetTester tester) =>
    _router(tester).routerDelegate.currentConfiguration.last.matchedLocation;

void main() {
  testWidgets('the form is a route under the journal', (tester) async {
    await _open(tester, _expense);

    expect(_path(tester), '/journal/j1/edit');
  });

  testWidgets('a journal older than five years still opens the date', (
    tester,
  ) async {
    final old = DateTime.now().subtract(const Duration(days: 365 * 6));
    final money = await _open(
      tester,
      _detail('EXPENSE', [postingJson('a1', 'e1', -25000)], at: old),
    );

    await tapId(tester, SemanticsIds.journalEditDateButton);

    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(money.calls, isEmpty);
  });

  testWidgets('a form for a journal the view no longer holds says so', (
    tester,
  ) async {
    await _open(
      tester,
      _detail('EXPENSE', [postingJson('zz', 'e1', -25000)]),
      edit: false,
    );

    _router(tester).push('/journal/j1/edit');
    await tester.pumpAndSettle();

    expect(find.text(_l10n.journalErrorNotFound), findsOneWidget);
    expect(byId(SemanticsIds.journalEditSaveButton), findsNothing);
  });

  testWidgets('an expense form starts as the journal and saves it as is', (
    tester,
  ) async {
    final money = await _open(tester, _expense);

    expect(_text(tester, SemanticsIds.journalEditAmountText), 'Rp 25.000');
    expect(find.text('Jago · Utama'), findsOneWidget);
    expect(find.text('Makan'), findsOneWidget);
    await _save(tester);

    final call = money.calls.single;
    expect(call.method, 'amend');
    expect(call.args, {
      'id': 'j1',
      'accountId': 'a1',
      'budgetId': 'e1',
      'fromAccountId': null,
      'fromBudgetId': null,
      'toAccountId': null,
      'toBudgetId': null,
      'amountMinor': 25000,
      'note': 'Kopi',
    });
    expect(call.at.difference(_at).inSeconds.abs(), lessThan(2));
    expect(byId(SemanticsIds.navActivityTab), findsOneWidget);
  });

  testWidgets('a changed amount, Budget and Wallet are sent', (tester) async {
    final money = await _open(tester, _expense);

    for (var i = 0; i < 5; i++) {
      await tapId(tester, '${SemanticsIds.addKeyItem}.back');
    }
    await type(tester, '4 000');
    await tapId(tester, SemanticsIds.journalEditFromBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.free');
    await tapId(tester, SemanticsIds.journalEditFromAccountButton);
    await tapId(tester, '${SemanticsIds.addAccountOption}.w2.p1');
    await _save(tester);

    final args = money.calls.single.args;
    expect(args['amountMinor'], 4000);
    expect(args['accountId'], 'p1');
    expect(args['budgetId'], isNull);
  });

  testWidgets('a picked day keeps the time of day', (tester) async {
    final money = await _open(tester, _expense);
    final day = _at.day == 10 ? 11 : 10;

    await tapId(tester, SemanticsIds.journalEditDateButton);
    await tester.tap(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('$day'),
      ),
    );
    await tester.tap(
      find
          .descendant(
            of: find.byType(DatePickerDialog),
            matching: find.byType(TextButton),
          )
          .last,
    );
    await tester.pumpAndSettle();
    await _save(tester);

    final sent = money.calls.single.at.toLocal();
    expect((sent.year, sent.month, sent.day), (_at.year, _at.month, day));
    expect((sent.hour, sent.minute), (_at.hour, _at.minute));
  });

  testWidgets('an income has a Wallet and no Budget', (tester) async {
    final money = await _open(tester, _income);

    expect(byId(SemanticsIds.journalEditFromBudgetButton), findsNothing);
    await tapId(tester, SemanticsIds.journalEditToAccountButton);
    await tapId(tester, '${SemanticsIds.addAccountOption}.w2.p2');
    await _save(tester);

    final args = money.calls.single.args;
    expect(args['accountId'], 'p2');
    expect(args['budgetId'], isNull);
  });

  testWidgets('a Budget transfer moves between two other Budgets', (
    tester,
  ) async {
    final money = await _open(tester, _budgets);

    expect(find.text('Makan'), findsOneWidget);
    expect(find.text('Dana Bebas'), findsOneWidget);
    await tapId(tester, SemanticsIds.journalEditFromBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.free');
    await tapId(tester, SemanticsIds.journalEditToBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');
    await _save(tester);

    final args = money.calls.single.args;
    expect(args['accountId'], 'a1');
    expect(args['fromBudgetId'], 'ff');
    expect(args['toBudgetId'], 'e1');
    expect(args['amountMinor'], 1000);
  });

  testWidgets('a Budget transfer cannot end where it starts', (tester) async {
    await _open(tester, _budgets);

    await tapId(tester, SemanticsIds.journalEditFromBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.free');

    expect(canPress(tester, SemanticsIds.journalEditSaveButton), isFalse);
    expect(find.text(_l10n.transferSame), findsOneWidget);
  });

  testWidgets('a Wallet transfer sends both sides', (tester) async {
    final money = await _open(tester, _wallets, view: fxServerView);

    await tapId(tester, SemanticsIds.journalEditToAccountButton);
    // Only Wallets in the journal's currency are offered.
    expect(byId('${SemanticsIds.addAccountOption}.usd1'), findsNothing);
    await tapId(tester, '${SemanticsIds.addAccountOption}.t1');
    await _save(tester);

    final args = money.calls.single.args;
    expect(args['fromAccountId'], 'a1');
    expect(args['fromBudgetId'], 'e1');
    expect(args['toAccountId'], 't1');
    expect(args['toBudgetId'], isNull);
    expect(args['accountId'], isNull);
  });

  testWidgets('a Wallet transfer into a budgeted Wallet names Dana Bebas', (
    tester,
  ) async {
    final money = await _open(tester, _wallets);

    await _save(tester);

    expect(money.calls.single.args['toAccountId'], 'p1');
    expect(money.calls.single.args['toBudgetId'], 'ff');
  });

  group('the server refuses', () {
    final cases = {
      'NOT_ALLOWED': _l10n.journalErrorNotAllowed,
      'ALREADY_REVERSED': _l10n.journalErrorReversed,
      'NOT_REVERSIBLE': _l10n.journalErrorReversed,
      'INSUFFICIENT_FUNDS': _l10n.journalErrorFunds,
      'VERSION_CONFLICT': _l10n.errorVersion,
      'VALIDATION_FAILED': _l10n.journalErrorInvalid,
    };
    for (final MapEntry(key: code, value: message) in cases.entries) {
      testWidgets(code, (tester) async {
        final money = await _open(tester, _expense);
        money.journalError = problemError(409, code);

        await _save(tester);

        expect(errorText(tester), message);
        expect(byId(SemanticsIds.journalEditSaveButton), findsOneWidget);
      });
    }

    testWidgets('a lost connection, then the retry keeps its key', (
      tester,
    ) async {
      final money = await _open(tester, _expense);
      money.journalError = problemError(503, 'UNAVAILABLE');

      await _save(tester);
      expect(errorText(tester), _l10n.errorGeneric);
      money.journalError = null;
      await _save(tester);

      expect(money.calls, hasLength(2));
      expect(money.calls.first.key, money.calls.last.key);
      expect(byId(SemanticsIds.navActivityTab), findsOneWidget);
    });
  });

  testWidgets('a correction that overdraws a Budget says so', (tester) async {
    final money = await _open(tester, _expense);
    money.overspent = true;

    await _save(tester);

    expect(find.textContaining('di bawah nol'), findsOneWidget);
  });

  group('no edit for', () {
    final cases = {
      'a Wallet transfer across currencies': _detail('FX_TRANSFER', [
        postingJson('a1', null, -1000),
        postingJson('usd1', null, 7, 'USD'),
      ]),
      'an allocation': _detail('ALLOCATION', [
        postingJson('a1', 'ff', -1000),
        postingJson('a1', 'e1', 1000),
      ]),
      'a voided journal': _detail('EXPENSE', [
        postingJson('a1', 'e1', -25000),
      ], reversedAt: '2026-12-15T11:00:00Z'),
    };
    for (final MapEntry(key: name, value: detail) in cases.entries) {
      testWidgets(name, (tester) async {
        await _open(tester, detail, view: fxServerView, edit: false);

        expect(byId(SemanticsIds.journalEditButton), findsNothing);
      });
    }
  });

  testWidgets('a Wallet that is gone: edit is off, with the reason', (
    tester,
  ) async {
    await _open(
      tester,
      _detail('EXPENSE', [postingJson('zz', 'e1', -25000)]),
      view: fxServerView,
      edit: false,
    );

    final button = find.descendant(
      of: byId(SemanticsIds.journalEditButton),
      matching: find.byType(OutlinedButton),
    );
    expect(tester.widget<OutlinedButton>(button).onPressed, isNull);
    expect(find.text(_l10n.journalEditUnavailable), findsOneWidget);
  });
}
