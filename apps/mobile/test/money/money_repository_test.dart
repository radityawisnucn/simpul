import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/api_error.dart';
import 'package:simpul/features/allocate/domain/allocation.dart';
import 'package:simpul/features/money/data/money_repository.dart';
import 'package:simpul_api/simpul_api.dart';

import '../support/fake_api.dart';
import '../support/money_fixtures.dart';

const _key = '11111111-1111-4111-8111-111111111111';
final _at = DateTime.utc(2026, 12, 15, 10);

(ApiMoneyRepository, FakeAdapter) _repo(Reply reply) {
  final api = SimpulApi(basePathOverride: 'http://api.test', interceptors: []);
  final adapter = FakeAdapter(reply);
  api.dio.httpClientAdapter = adapter;
  return (ApiMoneyRepository(api), adapter);
}

Map<String, Object?> _journalResult(List<String> warnings) => {
  'journal': {
    'id': 'j1',
    'type': 'EXPENSE',
    'occurredAt': '2026-12-15T10:00:00Z',
    'note': null,
    'postings': <Object?>[],
  },
  'balances': {
    'account': {'id': 'p1', 'balanceMinor': 1},
    'cell': {'accountId': 'p1', 'envelopeId': 'e1', 'balanceMinor': -5},
  },
  'warnings': warnings,
};

/// The reads `load` makes next to the lists: the period and the journals.
FakeReply? _period(String path, {Map<String, Object?>? journals}) =>
    switch (path) {
      '/budget/current' => FakeReply(200, currentBudgetJson()),
      '/reports/summary' => FakeReply(200, reportSummaryJson()),
      '/journals' => FakeReply(200, journals ?? journalListJson([])),
      _ => null,
    };

void main() {
  test('load reads the lists and one Wallet for its cells', () async {
    final (repo, adapter) = _repo((r) async {
      if (_period(r.path) case final reply?) return reply;
      switch (r.path) {
        case '/accounts':
          return FakeReply(
            200,
            accountListJson([
              accountJson(
                'w1',
                'Utama',
                balance: 1250000,
                pockets: [
                  accountJson('p1', 'Harian', parent: 'w1', balance: 1250000),
                ],
              ),
              accountJson('w2', 'Dolar', balance: 70, budgeted: false),
            ]),
          );
        case '/accounts/w1':
          return FakeReply(
            200,
            accountJson(
              'w1',
              'Utama',
              balance: 1250000,
              pockets: [
                accountJson(
                  'p1',
                  'Harian',
                  parent: 'w1',
                  balance: 1250000,
                  cells: [cellJson('ff', 410000), cellJson('e1', 840000)],
                ),
              ],
              cells: [],
            ),
          );
        case '/envelopes':
          return FakeReply(
            200,
            envelopeListJson([
              envelopeJson('ff', 'Dana Bebas', system: true, total: 410000),
              envelopeJson('e1', 'Makan', limit: 1800000, total: 840000),
            ]),
          );
      }
      return FakeReply.problem(404, 'NOT_FOUND');
    });

    final view = await repo.load();

    expect(adapter.to('/accounts/w2'), isEmpty);
    expect(view.freeFundsMinor, 410000);
    final pocket = view.wallets.first.pockets.single;
    expect(pocket.freeFundsMinor, 410000);
    expect(pocket.budgets.single.remainingMinor, 840000);
    expect(pocket.budgets.single.limitMinor, 1800000);
    expect(view.wallets.last.budgeted, isFalse);
  });

  test('load of no Wallets is an empty view', () async {
    final (repo, _) = _repo(
      (r) async =>
          _period(r.path) ??
          (r.path == '/accounts'
              ? FakeReply(200, accountListJson([]))
              : FakeReply(
                  200,
                  envelopeListJson([
                    envelopeJson('ff', 'Dana Bebas', system: true),
                  ]),
                )),
    );

    final view = await repo.load();

    expect(view.wallets, isEmpty);
    expect(view.totalMinor, 0);
  });

  test('load reads the period figures', () async {
    final (repo, adapter) = _repo(
      (r) async =>
          _period(r.path) ??
          (r.path == '/accounts'
              ? FakeReply(200, accountListJson([]))
              : FakeReply(
                  200,
                  envelopeListJson([
                    envelopeJson('ff', 'Dana Bebas', system: true),
                  ]),
                )),
    );

    final view = await repo.load();

    expect(adapter.to('/budget/current'), hasLength(1));
    expect(adapter.to('/reports/summary'), hasLength(1));
    expect(view.safePerDayMinor, 118000);
    expect(view.spentMinor, 5230000);
    expect(view.incomeMinor, 8500000);
    expect(view.periodStart, DateTime(2026, 12, 1));
    expect(view.periodEnd, DateTime(2026, 12, 31));
    expect(view.plannedIncomeMinor, 10000000);
  });

  test('load fails when the report fails', () async {
    final (repo, _) = _repo(
      (r) async => r.path == '/reports/summary'
          ? FakeReply.problem(503, 'UNAVAILABLE')
          : _period(r.path) ??
                (r.path == '/accounts'
                    ? FakeReply(200, accountListJson([]))
                    : FakeReply(
                        200,
                        envelopeListJson([
                          envelopeJson('ff', 'Dana Bebas', system: true),
                        ]),
                      )),
    );

    await expectLater(repo.load(), throwsA(isA<DioException>()));
  });

  test('load reads the journals as activity', () async {
    final (repo, adapter) = _repo(
      (r) async =>
          _period(
            r.path,
            journals: {
              ...journalListJson([
                journalItemJson('j1', 'EXPENSE', [
                  postingJson('w1', 'e1', -25000),
                ], note: 'Kopi'),
              ]),
              'nextCursor': 'c2',
            },
          ) ??
          (r.path == '/accounts'
              ? FakeReply(
                  200,
                  accountListJson([accountJson('w1', 'Utama', balance: 5)]),
                )
              : r.path == '/accounts/w1'
              ? FakeReply(
                  200,
                  accountJson('w1', 'Utama', cells: [cellJson('e1', 100)]),
                )
              : FakeReply(
                  200,
                  envelopeListJson([
                    envelopeJson('ff', 'Dana Bebas', system: true),
                    envelopeJson('e1', 'Makan'),
                  ]),
                )),
    );

    final view = await repo.load();

    expect(adapter.to('/journals'), hasLength(1));
    expect(view.activity.single.amountMinor, 25000);
    expect(view.activity.single.note, 'Kopi');
    expect(view.activity.single.from!.budget, 'Makan');
    expect(view.activityCursor, 'c2');
  });

  test('load fails when the journals fail', () async {
    final (repo, _) = _repo(
      (r) async => r.path == '/journals'
          ? FakeReply.problem(503, 'UNAVAILABLE')
          : _period(r.path) ??
                (r.path == '/accounts'
                    ? FakeReply(200, accountListJson([]))
                    : FakeReply(
                        200,
                        envelopeListJson([
                          envelopeJson('ff', 'Dana Bebas', system: true),
                        ]),
                      )),
    );

    await expectLater(repo.load(), throwsA(isA<DioException>()));
  });

  test('a failed call surfaces the problem code', () async {
    final (repo, _) = _repo(
      (_) async => FakeReply.problem(403, 'ONBOARDING_REQUIRED'),
    );

    await expectLater(
      repo.load(),
      throwsA(
        isA<DioException>().having(problemCode, 'code', 'ONBOARDING_REQUIRED'),
      ),
    );
  });

  test('expense sends the key and body, and flags an overspent cell', () async {
    final (repo, adapter) = _repo(
      (_) async => FakeReply(201, _journalResult(['CELL_OVERSPENT'])),
    );

    final outcome = await repo.expense(
      accountId: 'p1',
      budgetId: 'e1',
      amountMinor: 25000,
      idempotencyKey: _key,
      note: 'Kopi',
      occurredAt: _at,
    );

    expect(outcome.overspent, isTrue);
    final sent = adapter.requests.single;
    expect(sent.path, '/journals/expense');
    expect(sent.headers['Idempotency-Key'], _key);
    final body = sent.data as Map;
    expect(body['accountId'], 'p1');
    expect(body['envelopeId'], 'e1');
    expect(body['amountMinor'], 25000);
    expect(body['note'], 'Kopi');
    expect(body['occurredAt'], '2026-12-15T10:00:00.000Z');
  });

  test('income without a warning is not overspent', () async {
    final (repo, adapter) = _repo(
      (_) async => FakeReply(201, _journalResult([])),
    );

    final outcome = await repo.income(
      accountId: 'p1',
      amountMinor: 7500000,
      idempotencyKey: _key,
      occurredAt: _at,
    );

    expect(outcome.overspent, isFalse);
    expect(adapter.requests.single.path, '/journals/income');
    expect(adapter.requests.single.headers['Idempotency-Key'], _key);
  });

  test('income and expense send the category', () async {
    final (repo, adapter) = _repo(
      (_) async => FakeReply(201, _journalResult([])),
    );

    await repo.income(
      accountId: 'p1',
      amountMinor: 1000,
      idempotencyKey: _key,
      occurredAt: _at,
      categoryId: 'c-salary',
    );
    await repo.expense(
      accountId: 'p1',
      amountMinor: 1000,
      idempotencyKey: _key,
      occurredAt: _at,
    );

    expect((adapter.requests[0].data as Map)['categoryId'], 'c-salary');
    expect(
      (adapter.requests[1].data as Map).containsKey('categoryId'),
      isFalse,
    );
  });

  test('categories reads the catalog and keeps the kind', () async {
    final (repo, adapter) = _repo(
      (_) async => FakeReply(200, {
        'institutions': <Object?>[],
        'currencies': ['IDR'],
        'categories': [
          {'id': 'c1', 'code': 'food_drinks', 'type': 'EXPENSE', 'icon': 'x'},
          {'id': 'c2', 'code': 'salary', 'type': 'INCOME', 'icon': 'y'},
        ],
      }),
    );

    final all = await repo.categories();

    expect(adapter.requests.single.path, '/onboarding/catalog');
    expect(all, [
      (id: 'c1', code: 'food_drinks', income: false),
      (id: 'c2', code: 'salary', income: true),
    ]);
  });

  test('load carries the default category of a Budget', () async {
    final (repo, _) = _repo((r) async {
      if (_period(r.path) case final reply?) return reply;
      return r.path == '/accounts'
          ? FakeReply(200, accountListJson([]))
          : FakeReply(
              200,
              envelopeListJson([
                envelopeJson('ff', 'Dana Bebas', system: true),
                envelopeJson('e1', 'Makan', category: 'c-food'),
              ]),
            );
    });

    final view = await repo.load();

    expect(view.budgets.single.defaultCategoryId, 'c-food');
  });

  Map<String, Object?> transferResult(List<String> warnings) => {
    'journal': (_journalResult([])['journal'] as Map).cast<String, Object?>(),
    'balances': {'accounts': <Object?>[], 'cells': <Object?>[]},
    'warnings': warnings,
  };

  test('transfers post to their endpoints with the key', () async {
    final (repo, adapter) = _repo(
      (_) async => FakeReply(201, transferResult(['CELL_OVERSPENT'])),
    );

    final between = await repo.transferBudgets(
      accountId: 'p1',
      fromBudgetId: 'e1',
      toBudgetId: 'e2',
      amountMinor: 1000,
      idempotencyKey: _key,
      occurredAt: _at,
    );
    final accounts = await repo.transferAccounts(
      fromAccountId: 'p1',
      toAccountId: 'w2',
      amountMinor: 2000,
      idempotencyKey: _key,
      occurredAt: _at,
    );

    expect(between.overspent, isTrue);
    expect(accounts.overspent, isTrue);
    final [first, second] = adapter.requests;
    expect(first.path, '/transfers/envelope');
    expect((first.data as Map)['accountId'], 'p1');
    expect((first.data as Map)['amountMinor'], 1000);
    expect((first.data as Map)['fromEnvelopeId'], 'e1');
    expect((first.data as Map)['toEnvelopeId'], 'e2');
    expect(second.path, '/transfers/account');
    expect((second.data as Map)['fromAccountId'], 'p1');
    expect((second.data as Map).containsKey('fromEnvelopeId'), isFalse);
    expect(second.headers['Idempotency-Key'], _key);
  });

  test('transferFx posts both amounts, the Budgets and the key', () async {
    final (repo, adapter) = _repo(
      (_) async => FakeReply(201, transferResult(['FX_RATE_DEVIATION'])),
    );

    final outcome = await repo.transferFx(
      fromAccountId: 'a1',
      fromBudgetId: 'e1',
      toAccountId: 'usd',
      amountOutMinor: 1625000,
      amountInMinor: 10000,
      idempotencyKey: _key,
      occurredAt: _at,
    );

    expect(outcome.fxDeviation, isTrue);
    expect(outcome.overspent, isFalse);
    final r = adapter.requests.single;
    expect(r.path, '/transfers/fx');
    expect(r.headers['Idempotency-Key'], _key);
    final body = r.data as Map;
    expect(body['fromAccountId'], 'a1');
    expect(body['fromEnvelopeId'], 'e1');
    expect(body['toAccountId'], 'usd');
    expect(body.containsKey('toEnvelopeId'), isFalse);
    expect(body['amountOutMinor'], 1625000);
    expect(body['amountInMinor'], 10000);
  });

  test('transferFx without warnings is a plain outcome', () async {
    final (repo, _) = _repo((_) async => FakeReply(201, transferResult([])));

    final outcome = await repo.transferFx(
      fromAccountId: 'a1',
      toAccountId: 'usd',
      amountOutMinor: 1625000,
      amountInMinor: 10000,
      idempotencyKey: _key,
      occurredAt: _at,
    );

    expect(outcome.fxDeviation, isFalse);
  });

  test('a retry with the same inputs sends the same bytes', () async {
    final (repo, adapter) = _repo((r) async {
      return FakeReply(
        201,
        r.path.startsWith('/journals')
            ? _journalResult([])
            : transferResult([]),
      );
    });
    // A local time: the body carries it as UTC either way.
    final at = DateTime(2026, 12, 15, 17, 30);

    for (var i = 0; i < 2; i++) {
      await repo.income(
        accountId: 'p1',
        amountMinor: 1,
        idempotencyKey: _key,
        occurredAt: at,
      );
      await repo.expense(
        accountId: 'p1',
        amountMinor: 1,
        idempotencyKey: _key,
        occurredAt: at,
      );
      await repo.transferBudgets(
        accountId: 'p1',
        fromBudgetId: 'e1',
        toBudgetId: 'e2',
        amountMinor: 1,
        idempotencyKey: _key,
        occurredAt: at,
      );
      await repo.transferAccounts(
        fromAccountId: 'p1',
        toAccountId: 'w2',
        amountMinor: 1,
        idempotencyKey: _key,
        occurredAt: at,
      );
    }

    final bodies = [for (final r in adapter.requests) jsonEncode(r.data)];
    expect(bodies.sublist(4), bodies.sublist(0, 4));
    expect(bodies.first, contains(at.toUtc().toIso8601String()));
  });

  test('createTarget posts a SAVINGS Budget and returns its id', () async {
    final (repo, adapter) = _repo(
      (_) async => FakeReply(
        201,
        envelopeJson(
          'e9',
          'Liburan',
          kind: 'SAVINGS',
          target: 8000000,
          targetDate: '2027-06-30',
        ),
      ),
    );

    final id = await repo.createTarget(
      name: 'Liburan',
      targetMinor: 8000000,
      targetDate: DateTime(2027, 6, 30),
      parts: const [(name: 'Tiket', amountMinor: 3000000, paid: false)],
    );

    expect(id, 'e9');
    final sent = adapter.requests.single;
    expect(sent.method, 'POST');
    expect(sent.path, '/envelopes');
    final body = sent.data as Map;
    expect(body['name'], 'Liburan');
    expect(body['kind'], 'SAVINGS');
    expect(body['targetMinor'], 8000000);
    expect(body['targetDate'], '2027-06-30');
    expect(body['targetParts'], [
      {'name': 'Tiket', 'amountMinor': 3000000},
    ]);
    expect(body.containsKey('budgetLimitMinor'), isFalse);
  });

  test('allocate posts the lines with the key', () async {
    final (repo, adapter) = _repo(
      (_) async => FakeReply(201, {
        'id': 'j1',
        'type': 'ALLOCATION',
        'occurredAt': '2026-12-15T10:00:00Z',
        'note': null,
        'categoryId': null,
        'recurringItemId': null,
        'postings': <Object?>[],
        'createdAt': '2026-12-15T10:00:00Z',
        'reversedAt': null,
        'reversalOf': null,
        'reversedBy': null,
        'amendsId': null,
        'amendedBy': null,
      }),
    );

    final outcome = await repo.allocate(
      accountId: 'p1',
      lines: const [
        BudgetShare(budgetId: 'e1', amountMinor: 200000),
        BudgetShare(budgetId: 'e2', amountMinor: 50000),
      ],
      idempotencyKey: _key,
      occurredAt: _at,
    );

    expect(outcome.overspent, isFalse);
    final sent = adapter.requests.single;
    expect(sent.path, '/allocations');
    expect(sent.headers['Idempotency-Key'], _key);
    final body = sent.data as Map;
    expect(body['accountId'], 'p1');
    expect(body['occurredAt'], '2026-12-15T10:00:00.000Z');
    expect(body['lines'], [
      {'envelopeId': 'e1', 'amountMinor': 200000},
      {'envelopeId': 'e2', 'amountMinor': 50000},
    ]);
  });

  test('lastAllocation maps the lines and asks for the account', () async {
    final (repo, adapter) = _repo(
      (_) async => FakeReply(200, {
        'journalId': 'j1',
        'occurredAt': '2026-12-01T10:00:00Z',
        'lines': [
          {'envelopeId': 'e1', 'amountMinor': 1800000},
        ],
      }),
    );

    final lines = await repo.lastAllocation('p1');

    expect(adapter.requests.single.queryParameters['accountId'], 'p1');
    expect(lines, const [BudgetShare(budgetId: 'e1', amountMinor: 1800000)]);
  });

  test('lastAllocation of an account without one is empty', () async {
    final (repo, _) = _repo(
      (_) async => FakeReply(200, {'lines': <Object?>[]}),
    );

    expect(await repo.lastAllocation('p1'), isEmpty);
  });

  test('shortfalls map the amount and the basis', () async {
    final (repo, adapter) = _repo(
      (_) async => FakeReply(200, {
        'items': [
          {'envelopeId': 'e1', 'suggestedMinor': 600000, 'basis': 'LIMIT'},
          {'envelopeId': 'e3', 'suggestedMinor': 1650000, 'basis': 'TARGET'},
        ],
      }),
    );

    final items = await repo.shortfalls('p1');

    expect(adapter.requests.single.path, '/allocations/shortfalls');
    expect(adapter.requests.single.queryParameters['accountId'], 'p1');
    expect(items, const [
      Shortfall(
        budgetId: 'e1',
        suggestedMinor: 600000,
        basis: ShortfallBasis.limit,
      ),
      Shortfall(
        budgetId: 'e3',
        suggestedMinor: 1650000,
        basis: ShortfallBasis.target,
      ),
    ]);
  });

  test('accountHistory asks for one account and keeps the balance', () async {
    final (repo, adapter) = _repo(
      (r) async => FakeReply(200, {
        'items': [
          journalItemJson('j1', 'EXPENSE', [
            postingJson('a1', 'e1', -100),
          ], balance: 900),
        ],
        'nextCursor': 'c2',
      }),
    );

    final page = await repo.accountHistory('a1', cursor: 'c1');

    final query = adapter.requests.single.queryParameters;
    expect(query['accountId'], 'a1');
    expect(query['cursor'], 'c1');
    expect(page.items.single.runningBalanceMinor, 900);
    expect(page.nextCursor, 'c2');
  });

  test(
    'monthReport asks for the whole calendar month and maps the bucket',
    () async {
      final (repo, adapter) = _repo(
        (r) async => FakeReply(200, {
          'currency': 'IDR',
          'granularity': 'month',
          'from': '2026-02-01',
          'to': '2026-02-28',
          'series': [
            {
              'start': '2026-02-01',
              'inflowMinor': 3000000,
              'outflowMinor': 150000,
              'netMinor': 2850000,
            },
          ],
          'approximated': true,
          'foreignCurrencyExcluded': true,
          'excludedJournalCount': 2,
        }),
      );

      final report = await repo.monthReport(2026, 2);

      final query = adapter.requests.single.queryParameters;
      expect(query['from'].toString(), '2026-02-01');
      expect(query['to'].toString(), '2026-02-28');
      expect(query['granularity'], 'month');
      expect(report.inflowMinor, 3000000);
      expect(report.outflowMinor, 150000);
      expect(report.netMinor, 2850000);
      expect(report.foreignExcluded, isTrue);
      expect(report.excludedCount, 2);
      expect(report.approximated, isTrue);
    },
  );

  test(
    'ratioReport maps the three kinds and the unassigned spending',
    () async {
      final (repo, adapter) = _repo(
        (r) async => FakeReply(200, {
          'currency': 'IDR',
          'period': {'start': '2026-12-01', 'end': '2026-12-31'},
          'kinds': [
            {
              'kind': 'NEEDS',
              'spentMinor': 600,
              'shareTenths': 667,
              'targetPercent': 50,
            },
            {
              'kind': 'WANTS',
              'spentMinor': 300,
              'shareTenths': 333,
              'targetPercent': 30,
            },
            {
              'kind': 'SAVINGS',
              'spentMinor': 0,
              'shareTenths': 0,
              'targetPercent': 20,
            },
          ],
          'unassignedMinor': 40,
          'approximated': true,
          'foreignCurrencyExcluded': true,
          'excludedJournalCount': 2,
        }),
      );

      final ratio = await repo.ratioReport();

      expect(adapter.requests.single.path, endsWith('/reports/ratio'));
      expect(ratio.kinds.map((k) => k.kind), [
        EnvelopeKind.NEEDS,
        EnvelopeKind.WANTS,
        EnvelopeKind.SAVINGS,
      ]);
      expect(ratio.kinds.first.shareTenths, 667);
      expect(ratio.kinds.first.targetPercent, 50);
      expect(ratio.spentMinor, 900);
      expect(ratio.unassignedMinor, 40);
      expect(ratio.currency, 'IDR');
      expect(ratio.foreignExcluded, isTrue);
      expect(ratio.excludedCount, 2);
      expect(ratio.approximated, isTrue);
    },
  );

  test('monthTrend asks for six months ending at the given one', () async {
    final (repo, adapter) = _repo(
      (r) async => FakeReply(200, {
        'currency': 'IDR',
        'granularity': 'month',
        'from': '2026-09-01',
        'to': '2027-02-28',
        'series': [
          for (final (i, start) in [
            '2026-09-01',
            '2026-10-01',
            '2026-11-01',
            '2026-12-01',
            '2027-01-01',
            '2027-02-01',
          ].indexed)
            {
              'start': start,
              'inflowMinor': i * 100,
              'outflowMinor': i * 10,
              'netMinor': i * 90,
            },
        ],
        'approximated': true,
        'foreignCurrencyExcluded': false,
        'excludedJournalCount': 0,
      }),
    );

    final trend = await repo.monthTrend(2027, 2);

    final query = adapter.requests.single.queryParameters;
    expect(query['from'].toString(), '2026-09-01');
    expect(query['to'].toString(), '2027-02-28');
    expect(query['granularity'], 'month');
    expect(trend.currency, 'IDR');
    expect(trend.months.map((m) => (m.year, m.month)), [
      (2026, 9),
      (2026, 10),
      (2026, 11),
      (2026, 12),
      (2027, 1),
      (2027, 2),
    ]);
    expect(trend.months.last.inflowMinor, 500);
    expect(trend.months.last.outflowMinor, 50);
    expect(trend.approximated, isTrue);
  });

  test('journal reads one journal by id', () async {
    final (repo, adapter) = _repo(
      (r) async => FakeReply(
        200,
        journalDetailJson('j1', 'EXPENSE', [
          postingJson('a1', 'e1', -100),
        ], note: 'Kopi'),
      ),
    );

    final j = await repo.journal('j1');

    expect(adapter.requests.single.path, '/journals/j1');
    expect(j.note, 'Kopi');
    expect(j.postings.single.amountMinor, -100);
  });

  test('reverse posts to the journal with its key', () async {
    final (repo, adapter) = _repo(
      (r) async => FakeReply(201, _journalResult([])),
    );

    final outcome = await repo.reverse('j1', idempotencyKey: _key);

    final sent = adapter.requests.single;
    expect(sent.method, 'POST');
    expect(sent.path, '/journals/j1/reverse');
    expect(sent.headers['Idempotency-Key'], _key);
    expect(outcome.overspent, isFalse);
  });

  test('amendJournal sends the corrected expense in full', () async {
    final (repo, adapter) = _repo(
      (r) async => FakeReply(201, _journalResult([])),
    );

    await repo.amendJournal(
      id: 'j1',
      accountId: 'p1',
      budgetId: 'e1',
      amountMinor: 900,
      occurredAt: _at,
      note: 'Kopi',
      idempotencyKey: _key,
    );

    final sent = adapter.requests.single;
    expect(sent.path, '/journals/j1/amend');
    expect(sent.headers['Idempotency-Key'], _key);
    final body = sent.data as Map;
    expect(body['accountId'], 'p1');
    expect(body['envelopeId'], 'e1');
    expect(body['amountMinor'], 900);
    expect(body['note'], 'Kopi');
    expect(DateTime.parse('${body['occurredAt']}'), _at);
    expect(body.containsKey('fromAccountId'), isFalse);
  });

  test('amendJournal sends both sides of a transfer', () async {
    final (repo, adapter) = _repo(
      (r) async => FakeReply(201, _journalResult([])),
    );

    await repo.amendJournal(
      id: 'j1',
      fromAccountId: 'a1',
      fromBudgetId: 'e1',
      toAccountId: 'p1',
      toBudgetId: 'ff',
      amountMinor: 900,
      occurredAt: _at,
      idempotencyKey: _key,
    );

    final body = adapter.requests.single.data as Map;
    expect(body['fromAccountId'], 'a1');
    expect(body['fromEnvelopeId'], 'e1');
    expect(body['toAccountId'], 'p1');
    expect(body['toEnvelopeId'], 'ff');
    expect(body.containsKey('accountId'), isFalse);
  });

  test(
    'updateJournal sends an empty note to clear it, and the category',
    () async {
      final (repo, adapter) = _repo(
        (r) async => FakeReply(
          200,
          journalDetailJson('j1', 'EXPENSE', [postingJson('a1', 'e1', -100)]),
        ),
      );

      await repo.updateJournal('j1', note: '');
      await repo.updateJournal('j1', note: 'Kopi', categoryId: 'c1');

      final sent = adapter.requests.first;
      expect(sent.method, 'PATCH');
      expect(sent.path, '/journals/j1');
      expect((sent.data as Map)['note'], '');
      expect((sent.data as Map).containsKey('categoryId'), isFalse);
      expect((adapter.requests.last.data as Map)['categoryId'], 'c1');
    },
  );

  test('createWallet posts a Wallet with its opening balance', () async {
    final (repo, adapter) = _repo(
      (r) async => FakeReply(201, accountJson('w9', 'Utama')),
    );

    await repo.createWallet(
      name: 'Utama',
      type: 'BANK',
      institutionCode: 'bca',
      institutionName: 'BCA',
      currency: 'IDR',
      budgeted: true,
      openingMinor: 500000,
      idempotencyKey: _key,
    );

    final sent = adapter.requests.single;
    expect(sent.method, 'POST');
    expect(sent.path, '/accounts');
    expect(sent.headers['Idempotency-Key'], _key);
    expect(sent.data, {
      'name': 'Utama',
      'type': 'BANK',
      'institutionCode': 'bca',
      'institutionName': 'BCA',
      'currency': 'IDR',
      'isBudgeted': true,
      'openingBalanceMinor': 500000,
    });
  });

  test('createWallet with no opening balance sends none', () async {
    final (repo, adapter) = _repo(
      (r) async => FakeReply(201, accountJson('w9', 'Utama')),
    );

    await repo.createWallet(
      name: 'Utama',
      type: 'CASH',
      institutionCode: 'cash',
      institutionName: 'Tunai',
      currency: 'IDR',
      budgeted: false,
      openingMinor: 0,
      idempotencyKey: _key,
    );

    expect(
      (adapter.requests.single.data as Map).containsKey('openingBalanceMinor'),
      isFalse,
    );
  });

  test('createPocket sends only its name and its Wallet', () async {
    final (repo, adapter) = _repo(
      (r) async => FakeReply(201, accountJson('p9', 'Harian', parent: 'w1')),
    );

    await repo.createPocket(
      walletId: 'w1',
      name: 'Harian',
      idempotencyKey: _key,
    );

    expect(adapter.requests.single.data, {
      'name': 'Harian',
      'parentAccountId': 'w1',
    });
  });

  test('renameAccount patches with the version just read', () async {
    final (repo, adapter) = _repo((r) async {
      if (r.method == 'GET') {
        return FakeReply(200, {...accountJson('w1', 'Utama'), 'version': 4});
      }
      return FakeReply(200, accountJson('w1', 'Baru'));
    });

    await repo.renameAccount('w1', 'Baru');

    final [read, patch] = adapter.requests;
    expect(read.path, '/accounts/w1');
    expect(patch.method, 'PATCH');
    expect(patch.data, {'version': 4, 'name': 'Baru'});
  });

  test('adjustAccount posts the real balance with its key', () async {
    final (repo, adapter) = _repo(
      (r) async => FakeReply(201, _journalResult([])),
    );

    final outcome = await repo.adjustAccount(
      accountId: 'p1',
      balanceMinor: 123000,
      idempotencyKey: _key,
    );

    final sent = adapter.requests.single;
    expect(sent.path, '/accounts/p1/adjust');
    expect(sent.headers['Idempotency-Key'], _key);
    expect((sent.data as Map)['balanceMinor'], 123000);
    expect(outcome.overspent, isFalse);
  });

  test('archiveAccount posts to the archive path', () async {
    final (repo, adapter) = _repo((r) async => FakeReply(204));

    await repo.archiveAccount('w1');

    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.path, '/accounts/w1/archive');
  });

  /// A server that has the Budget at version 3 and takes every patch.
  (ApiMoneyRepository, FakeAdapter) budgetRepo({int? limit}) => _repo(
    (r) async => FakeReply(200, {
      ...envelopeJson('e1', 'Makan', limit: limit),
      'version': 3,
    }),
  );

  test('updateBudget renames with the version just read', () async {
    final (repo, adapter) = budgetRepo(limit: 500000);

    await repo.updateBudget('e1', name: 'Baru');

    final [read, patch] = adapter.requests;
    expect(read.path, '/envelopes/e1');
    expect(patch.method, 'PATCH');
    expect(patch.data, {'version': 3, 'name': 'Baru'});
  });

  test('updateBudget keeps the period of a limit it changes', () async {
    final (repo, adapter) = budgetRepo(limit: 500000);

    await repo.updateBudget('e1', limitMinor: 700000);

    expect(adapter.requests.last.data, {
      'version': 3,
      'budgetPeriod': 'MONTHLY',
      'budgetLimitMinor': 700000,
    });
  });

  test('updateBudget gives a Budget with no limit a monthly one', () async {
    final (repo, adapter) = budgetRepo();

    await repo.updateBudget('e1', limitMinor: 700000);

    expect((adapter.requests.last.data as Map)['budgetPeriod'], 'MONTHLY');
  });

  test('updateBudget with a zero limit removes it', () async {
    final (repo, adapter) = budgetRepo(limit: 500000);

    await repo.updateBudget('e1', limitMinor: 0);

    expect(adapter.requests.last.data, {'version': 3, 'budgetPeriod': 'NONE'});
  });

  test('updateBudget sets the target of a savings Budget', () async {
    final (repo, adapter) = budgetRepo();

    await repo.updateBudget('e1', targetMinor: 6000000);

    expect(adapter.requests.last.data, {'version': 3, 'targetMinor': 6000000});
  });

  test('updateBudget sends the kind, and a period without a limit', () async {
    final (repo, adapter) = budgetRepo(limit: 500000);

    await repo.updateBudget('e1', kind: 'WANTS', period: 'WEEKLY');

    expect(adapter.requests.last.data, {
      'version': 3,
      'kind': 'WANTS',
      'budgetPeriod': 'WEEKLY',
    });
  });

  test('updateBudget with a period and a limit sends both', () async {
    final (repo, adapter) = budgetRepo();

    await repo.updateBudget('e1', period: 'DAILY', limitMinor: 30000);

    expect(adapter.requests.last.data, {
      'version': 3,
      'budgetPeriod': 'DAILY',
      'budgetLimitMinor': 30000,
    });
  });

  test('updateBudget period NONE removes the limit', () async {
    final (repo, adapter) = budgetRepo(limit: 500000);

    await repo.updateBudget('e1', period: 'NONE');

    expect(adapter.requests.last.data, {'version': 3, 'budgetPeriod': 'NONE'});
  });

  test('updateBudget sends the target date as a plain date', () async {
    final (repo, adapter) = budgetRepo();

    await repo.updateBudget('e1', targetDate: DateTime(2027, 3, 9));

    expect(adapter.requests.last.data, {
      'version': 3,
      'targetDate': '2027-03-09',
    });
  });

  test('updateBudget sends an empty list to remove the parts', () async {
    final (repo, adapter) = budgetRepo();

    await repo.updateBudget('e1', parts: const []);

    expect(adapter.requests.last.data, {
      'version': 3,
      'targetParts': <Object>[],
    });
  });

  test('archiveBudget posts to the archive path', () async {
    final (repo, adapter) = _repo((r) async => FakeReply(204));

    await repo.archiveBudget('e1');

    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.path, '/envelopes/e1/archive');
  });
}
