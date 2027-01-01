import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/money/data/money_mapper.dart';
import 'package:simpul_api/simpul_api.dart';

import '../record/server_fixture.dart' show fxServerView, serverView;
import '../support/money_fixtures.dart';

AccountList _accounts(
  List<Map<String, Object?>> wallets, {
  int? grandTotal,
  Map<String, Object?>? fx,
}) => standardSerializers.deserializeWith(
  AccountList.serializer,
  accountListJson(wallets, grandTotal: grandTotal, fx: fx),
)!;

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

ReportSummary _summary({int excluded = 0, bool approximated = false}) =>
    standardSerializers.deserializeWith(
      ReportSummary.serializer,
      reportSummaryJson(excluded: excluded, approximated: approximated),
    )!;

List<JournalListItem> _journals(List<Map<String, Object?>> items) =>
    standardSerializers
        .deserializeWith(JournalList.serializer, journalListJson(items))!
        .items
        .toList();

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

  test('grandTotal and fx fill the view', () {
    final view = moneyViewOf(
      accounts: _accounts(
        [
          accountJson('w1', 'Utama', balance: 1000000),
          accountJson(
            'w2',
            'Dolar',
            balance: 25000,
            currency: 'USD',
            budgeted: false,
          ),
        ],
        grandTotal: 5062500,
        fx: {'rate': '16250', 'rateDate': '2026-12-18', 'stale': true},
      ),
      envelopes: _envelopes([freeFunds]),
      cells: const {},
    );

    expect(view.convertedTotalMinor, 5062500);
    expect(view.totalMinor, 5062500);
    expect(view.fx!.rate, '16250');
    expect(view.fx!.rateDate, DateTime(2026, 12, 18));
    expect(view.fx!.stale, isTrue);
  });

  test('no grandTotal leaves the total on the base Wallets', () {
    final view = moneyViewOf(
      accounts: _accounts([
        accountJson('w1', 'Utama', balance: 1000000),
        accountJson(
          'w2',
          'Dolar',
          balance: 25000,
          currency: 'USD',
          budgeted: false,
        ),
      ]),
      envelopes: _envelopes([freeFunds]),
      cells: const {},
    );

    expect(view.convertedTotalMinor, isNull);
    expect(view.fx, isNull);
    expect(view.totalMinor, 1000000);
  });

  test('the summary says what it left out or approximated', () {
    final view = moneyViewOf(
      accounts: _accounts([]),
      envelopes: _envelopes([freeFunds]),
      cells: const {},
      summary: _summary(excluded: 3, approximated: true),
    );

    expect(view.foreignExcludedCount, 3);
    expect(view.approximated, isTrue);
  });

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

  test('what is spent on each Budget comes from the server', () {
    final v = moneyViewOf(
      accounts: _accounts([accountJson('w1', 'Utama', balance: 0)]),
      envelopes: _envelopes([freeFunds]),
      cells: const {},
      current: standardSerializers.deserializeWith(
        CurrentBudget.serializer,
        currentBudgetJson(spent: {'e1': 450000}),
      ),
    );
    expect(v.budgetSpent, {'e1': 450000});
  });

  group('target date and required contribution (BR-29)', () {
    final goal = envelopeJson(
      'e3',
      'Dana Darurat',
      kind: 'SAVINGS',
      target: 6000000,
      targetDate: '2027-06-30',
      required: 450000,
    );

    MoneyView view(Map<String, List<(String, int)>> cells) => moneyViewOf(
      accounts: _accounts([
        accountJson(
          'w1',
          'Utama',
          balance: 2000000,
          pockets: [
            accountJson('p1', 'Harian', parent: 'w1', balance: 1000000),
            accountJson('p2', 'Tabungan', parent: 'w1', balance: 1000000),
          ],
        ),
      ]),
      envelopes: _envelopes([freeFunds, goal]),
      cells: {for (final e in cells.entries) e.key: _cells(e.value)},
    );

    test('a SAVINGS Budget carries its date and required amount', () {
      final b = view({
        'p2': [('e3', 600000)],
      }).wallets.single.pockets.last.budgets.single;
      expect(b.targetDate, DateTime(2027, 6, 30));
      expect(b.requiredPerPeriodMinor, 450000);
    });

    test('two cells keep the required amount once and the date', () {
      final v = view({
        'p1': [('e3', 100000)],
        'p2': [('e3', 600000)],
      });
      final b = v.budgets.single;
      expect(b.remainingMinor, 700000);
      expect(b.requiredPerPeriodMinor, 450000);
      expect(b.targetDate, DateTime(2027, 6, 30));
    });

    test('a SAVINGS Budget without a target has no goal to reach', () {
      final b = moneyViewOf(
        accounts: _accounts([accountJson('w1', 'Utama', balance: 600000)]),
        envelopes: _envelopes([
          freeFunds,
          envelopeJson('e4', 'Tabungan', kind: 'SAVINGS'),
        ]),
        cells: {
          'w1': _cells([('e4', 600000)]),
        },
      ).wallets.single.budgets.single;
      expect(b.target, isTrue);
      expect(b.limitMinor, 0);
    });

    test('a Budget without a date has neither', () {
      final b = moneyViewOf(
        accounts: _accounts([accountJson('w1', 'Utama', balance: 600000)]),
        envelopes: _envelopes([freeFunds, darurat]),
        cells: {
          'w1': _cells([('e3', 600000)]),
        },
      ).wallets.single.budgets.single;
      expect(b.targetDate, isNull);
      expect(b.requiredPerPeriodMinor, isNull);
    });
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

  test('a Budget with no money in any account is still listed', () {
    final view = moneyViewOf(
      accounts: _accounts([accountJson('w1', 'Utama', balance: 150)]),
      envelopes: _envelopes([freeFunds, makan, internet]),
      cells: {
        'w1': _cells([('ff', 100), ('e2', 50)]),
      },
    );

    expect([for (final b in view.budgets) b.name], ['Internet', 'Makan']);
    final empty = view.budgets.last;
    expect(empty.remainingMinor, 0);
    expect(empty.limitMinor, 500000);
    // The Wallet shows only the cells it has.
    expect([for (final b in view.wallets.single.budgets) b.name], ['Internet']);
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

  group('activityOf', () {
    List<ActivityRecord> of(List<Map<String, Object?>> items) =>
        activityOf(_journals(items), serverView);

    test('an expense maps the account and the Budget', () {
      final [r] = of([
        journalItemJson('j1', 'EXPENSE', [
          postingJson('a1', 'e1', -25000),
        ], note: 'Kopi'),
      ]);

      expect(r.kind, ActivityKind.expense);
      expect(r.amountMinor, 25000);
      expect(r.currency, 'IDR');
      expect(r.note, 'Kopi');
      expect(r.to, isNull);
      expect(r.from!.account, 'Jago · Utama');
      expect(r.from!.budget, 'Makan');
      expect(r.from!.budgeted, isTrue);
      expect(r.from!.place, (walletId: 'a1', pocket: null, budget: 'e1'));
    });

    test('an income lands in Dana Bebas of a Pocket', () {
      final [r] = of([
        journalItemJson('j1', 'INCOME', [postingJson('p1', 'ff', 7500000)]),
      ]);

      expect(r.kind, ActivityKind.income);
      expect(r.amountMinor, 7500000);
      expect(r.from, isNull);
      expect(r.to!.account, 'BCA · Harian');
      expect(r.to!.budget, isNull);
      expect(r.to!.place, (walletId: 'w2', pocket: 'p1', budget: null));
    });

    test('a transfer between Budgets keeps both sides', () {
      final [r] = of([
        journalItemJson('j1', 'ENVELOPE_TRANSFER', [
          postingJson('a1', 'e1', -5000),
          postingJson('a1', 'ff', 5000),
        ]),
      ]);

      expect(r.kind, ActivityKind.transferBudgets);
      expect(r.amountMinor, 5000);
      expect(r.from!.budget, 'Makan');
      expect(r.to!.budget, isNull);
      expect(r.to!.budgeted, isTrue);
    });

    test('an account transfer keeps both accounts', () {
      final [r] = of([
        journalItemJson('j1', 'ACCOUNT_TRANSFER', [
          postingJson('a1', 'ff', -9000),
          postingJson('p1', 'ff', 9000),
        ]),
      ]);

      expect(r.kind, ActivityKind.transferAccounts);
      expect(r.amountMinor, 9000);
      expect(r.from!.account, 'Jago · Utama');
      expect(r.to!.account, 'BCA · Harian');
    });

    test('an FX transfer keeps what left and what arrived', () {
      final [r] = activityOf(
        _journals([
          journalItemJson('j1', 'FX_TRANSFER', [
            postingJson('a1', 'ff', -81250),
            postingJson('usd1', null, 500, 'USD'),
          ]),
        ]),
        fxServerView,
      );

      expect(r.kind, ActivityKind.transferCurrencies);
      expect((r.amountMinor, r.currency), (81250, 'IDR'));
      expect((r.amountInMinor, r.currencyIn), (500, 'USD'));
      expect(r.from!.account, 'Jago · Utama');
      expect(r.to!.account, 'Wise · Dolar');
    });

    test('a tracking account has no Budget side', () {
      final [r] = of([
        journalItemJson('j1', 'EXPENSE', [postingJson('t1', null, -1000)]),
      ]);

      expect(r.from!.budgeted, isFalse);
      expect(r.from!.account, 'Tunai · Dompet');
    });

    test('an allocation moves Dana Bebas into the Budgets of its lines', () {
      final [r] = of([
        journalItemJson('j1', 'ALLOCATION', [
          postingJson('a1', 'ff', -30000),
          postingJson('a1', 'e1', 20000),
          postingJson('a1', 'e2', 10000),
        ]),
      ]);

      expect(r.kind, ActivityKind.allocation);
      expect(r.amountMinor, 30000);
      expect(r.from!.budget, isNull);
      expect(r.to!.budget, 'Makan');
    });

    test('an adjustment keeps its sign', () {
      final [down, up] = of(
        [
          journalItemJson('j1', 'ADJUSTMENT', [postingJson('a1', 'ff', -5000)]),
          journalItemJson('j2', 'ADJUSTMENT', [postingJson('a1', 'ff', 7000)]),
        ].reversed.toList(),
      );

      expect(down.kind, ActivityKind.adjustment);
      expect(
        (down.amountMinor, down.from != null, down.to),
        (5000, true, null),
      );
      expect(up.kind, ActivityKind.adjustment);
      expect((up.amountMinor, up.from, up.to != null), (7000, null, true));
    });

    test('an asset sale comes in and is no income', () {
      final [r] = of([
        journalItemJson('j1', 'ASSET_SALE', [postingJson('a1', 'ff', 190)]),
      ]);

      expect(r.kind, ActivityKind.assetSale);
      expect((r.amountMinor, r.from, r.to != null), (190, null, true));
    });

    test('an opening balance lands in the account', () {
      final [r] = of([
        journalItemJson('j1', 'OPENING_BALANCE', [
          postingJson('p1', 'ff', 1000000),
        ]),
      ]);

      expect(r.kind, ActivityKind.openingBalance);
      expect(r.amountMinor, 1000000);
      expect(r.to!.account, 'BCA · Harian');
    });

    test('a reversal mirrors the postings of the journal it voids', () {
      final [r] = of([
        journalItemJson('j2', 'REVERSAL', [
          postingJson('a1', 'e1', 25000),
        ], reversalOf: 'j1'),
      ]);

      expect(r.kind, ActivityKind.reversal);
      expect(r.amountMinor, 25000);
      expect(r.from, isNull);
      expect(r.to!.budget, 'Makan');
    });

    test('a voided journal stays, marked', () {
      final [r] = of([
        journalItemJson('j1', 'EXPENSE', [
          postingJson('a1', 'e1', -100),
        ], reversedAt: '2026-12-15T11:00:00Z'),
      ]);

      expect(r.kind, ActivityKind.expense);
      expect(r.voided, isTrue);
    });

    test('the newest journal of an amend chain carries the first amount', () {
      final [r] = of([
        journalItemJson('j3', 'EXPENSE', [
          postingJson('a1', 'e1', -30000),
        ], originalAmountMinor: 25000),
      ]);

      expect((r.amountMinor, r.originalAmountMinor), (30000, 25000));
    });

    test('every journal type is a row, none is left out', () {
      expect(
        of([
          journalItemJson('j1', 'INCOME', [postingJson('p1', 'ff', 100)]),
          journalItemJson('j2', 'EXPENSE', [postingJson('a1', 'e1', -100)]),
          journalItemJson('j3', 'ENVELOPE_TRANSFER', [
            postingJson('a1', 'e1', -100),
            postingJson('a1', 'ff', 100),
          ]),
          journalItemJson('j4', 'ALLOCATION', [
            postingJson('a1', 'ff', -100),
            postingJson('a1', 'e1', 100),
          ]),
          journalItemJson('j5', 'ACCOUNT_TRANSFER', [
            postingJson('a1', 'ff', -100),
            postingJson('p1', 'ff', 100),
          ]),
          journalItemJson('j6', 'ADJUSTMENT', [postingJson('a1', 'ff', -100)]),
          journalItemJson('j7', 'OPENING_BALANCE', [
            postingJson('a1', 'ff', 100),
          ]),
          journalItemJson('j8', 'REVERSAL', [
            postingJson('a1', 'e1', 100),
          ], reversalOf: 'j2'),
        ]),
        hasLength(8),
      );
    });

    test('a journal on an unknown account is skipped, not thrown', () {
      expect(
        of([
          journalItemJson('j1', 'EXPENSE', [postingJson('gone', 'e1', -100)]),
        ]),
        isEmpty,
      );
    });

    test('a Budget the view no longer has keeps the row without its name', () {
      final [r] = of([
        journalItemJson('j1', 'EXPENSE', [postingJson('a1', 'old', -100)]),
      ]);

      expect(r.from!.budgeted, isFalse);
      expect(r.from!.account, 'Jago · Utama');
    });

    test('the order is oldest first', () {
      final rows = of([
        journalItemJson('j2', 'EXPENSE', [
          postingJson('a1', 'e1', -2),
        ], at: '2026-12-16T10:00:00Z'),
        journalItemJson('j1', 'EXPENSE', [
          postingJson('a1', 'e1', -1),
        ], at: '2026-12-15T10:00:00Z'),
      ]);

      expect(rows.map((r) => r.amountMinor), [1, 2]);
    });
  });
}
