import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/money/data/money_mapper.dart';
import 'package:simpul_api/simpul_api.dart';

import '../support/money_fixtures.dart';

AccountList _accounts(List<Map<String, Object?>> wallets) => standardSerializers
    .deserializeWith(AccountList.serializer, accountListJson(wallets))!;

EnvelopeList _envelopes(List<Map<String, Object?>> items, {int total = 0}) =>
    standardSerializers.deserializeWith(
      EnvelopeList.serializer,
      envelopeListJson(items, total: total),
    )!;

List<AccountCell> _cells(List<(String, int)> cells) => [
  for (final (envelope, balance) in cells)
    standardSerializers.deserializeWith(
      AccountCell.serializer,
      cellJson(envelope, balance),
    )!,
];

CurrentBudget _current() => standardSerializers.deserializeWith(
  CurrentBudget.serializer,
  currentBudgetJson(),
)!;

ReportSummary _summary() => standardSerializers.deserializeWith(
  ReportSummary.serializer,
  reportSummaryJson(),
)!;

void main() {
  final freeFunds = envelopeJson(
    'ff',
    'Dana Bebas',
    system: true,
    total: 1760000,
  );
  final makan = envelopeJson('e1', 'Makan', limit: 500000);
  final internet = envelopeJson('e2', 'Internet');
  final darurat = envelopeJson(
    'e3',
    'Dana Darurat',
    kind: 'SAVINGS',
    target: 6000000,
  );

  test('an empty list is an empty view', () {
    final view = moneyViewOf(
      accounts: _accounts([]),
      envelopes: _envelopes([envelopeJson('ff', 'Dana Bebas', system: true)]),
      cells: {},
    );

    expect(view.wallets, isEmpty);
    expect(view.budgets, isEmpty);
    expect(view.freeFundsMinor, 0);
    expect(view.freeFundsId, 'ff');
    expect(view.currency, 'IDR');
  });

  test('a Wallet with Pockets maps balances, Free Funds and Budgets', () {
    final view = moneyViewOf(
      accounts: _accounts([
        accountJson(
          'w1',
          'Utama',
          balance: 3250000,
          pockets: [
            accountJson('p1', 'Harian', parent: 'w1', balance: 1250000),
            accountJson('p2', 'Tabungan', parent: 'w1', balance: 2000000),
          ],
        ),
      ]),
      envelopes: _envelopes([freeFunds, makan, internet, darurat]),
      cells: {
        'p1': _cells([('ff', 360000), ('e1', 500000), ('e2', 395000)]),
        'p2': _cells([('ff', 1400000), ('e3', 600000)]),
      },
    );

    final w = view.wallets.single;
    expect(w.id, 'w1');
    expect(w.balanceMinor, 3250000);
    expect(w.freeFundsMinor, 0);
    expect(w.budgeted, isTrue);
    expect(w.budgets, isEmpty);
    final [harian, tabungan] = w.pockets;
    expect(harian.id, 'p1');
    expect(harian.balanceMinor, 1250000);
    expect(harian.freeFundsMinor, 360000);
    expect([for (final b in harian.budgets) b.name], ['Makan', 'Internet']);
    expect(harian.budgets.first.id, 'e1');
    expect(harian.budgets.first.remainingMinor, 500000);
    expect(harian.budgets.first.limitMinor, 500000);
    expect(harian.budgets.first.target, isFalse);
    final goal = tabungan.budgets.single;
    expect(goal.target, isTrue);
    expect(goal.limitMinor, 6000000);
    expect(goal.remainingMinor, 600000);
    // A Budget without a limit shows everything it holds.
    expect(harian.budgets.last.limitMinor, 395000);
    expect(view.freeFundsMinor, 1760000);
    expect(view.budgets, hasLength(3));
  });

  test('a Budget over two accounts keeps its limit once (BR-26)', () {
    final view = moneyViewOf(
      accounts: _accounts([
        accountJson(
          'w1',
          'Utama',
          balance: 2000000,
          pockets: [
            accountJson('p1', 'Harian', parent: 'w1', balance: 1000000),
            accountJson('p2', 'Lain', parent: 'w1', balance: 1000000),
          ],
        ),
      ]),
      envelopes: _envelopes([freeFunds, makan]),
      cells: {
        'p1': _cells([('e1', 300000)]),
        'p2': _cells([('e1', -20000)]),
      },
    );

    final [a, b] = [
      for (final p in view.wallets.single.pockets) p.budgets.single,
    ];
    expect(a.limitMinor + b.limitMinor, 500000);
    expect(a.remainingMinor + b.remainingMinor, 280000);
    expect(b.remainingMinor, -20000);
  });

  test('a Wallet without Pockets and a tracking Wallet', () {
    final view = moneyViewOf(
      accounts: _accounts([
        accountJson('w1', 'Gaji', balance: 900000),
        accountJson('w2', 'Dolar', balance: 70, budgeted: false),
      ]),
      envelopes: _envelopes([freeFunds, makan]),
      cells: {
        'w1': _cells([('ff', 400000), ('e1', 500000)]),
      },
    );

    final [gaji, dolar] = view.wallets;
    expect(gaji.pockets, isEmpty);
    expect(gaji.freeFundsMinor, 400000);
    expect(gaji.budgets.single.name, 'Makan');
    expect(dolar.budgeted, isFalse);
    expect(dolar.freeFundsMinor, 0);
    expect(dolar.budgets, isEmpty);
  });

  test('archived Wallets, Pockets and Budgets are left out', () {
    final view = moneyViewOf(
      accounts: _accounts([
        accountJson(
          'w1',
          'Utama',
          balance: 1000000,
          pockets: [
            accountJson('p1', 'Harian', parent: 'w1', balance: 1000000),
            accountJson('p2', 'Lama', parent: 'w1', archived: true),
          ],
        ),
        accountJson('w2', 'Lama', archived: true),
      ]),
      envelopes: _envelopes([
        freeFunds,
        makan,
        envelopeJson('e9', 'Lama', archived: true),
      ]),
      cells: {
        'p1': _cells([('e1', 100), ('e9', 5)]),
      },
    );

    expect([for (final w in view.wallets) w.id], ['w1']);
    final pockets = view.wallets.single.pockets;
    expect([for (final p in pockets) p.id], ['p1']);
    expect([for (final b in pockets.single.budgets) b.id], ['e1']);
    expect([for (final b in view.budgets) b.id], ['e1']);
  });

  test('period figures come from the budget and the summary', () {
    final view = moneyViewOf(
      accounts: _accounts([]),
      envelopes: _envelopes([freeFunds]),
      cells: {},
      current: _current(),
      summary: _summary(),
    );

    expect(view.safePerDayMinor, 118000);
    expect(view.spentMinor, 5230000);
    expect(view.incomeMinor, 8500000);
    expect(view.plannedIncomeMinor, 10000000);
  });

  test('without them the figures stay unset', () {
    final view = moneyViewOf(
      accounts: _accounts([]),
      envelopes: _envelopes([freeFunds]),
      cells: {},
    );

    expect(view.safePerDayMinor, isNull);
    expect(view.spentMinor, 0);
    expect(view.incomeMinor, 0);
    expect(view.plannedIncomeMinor, 0);
  });
}
