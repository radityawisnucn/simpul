import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/bills/data/bills_repository.dart';
import 'package:simpul/features/bills/domain/bill.dart';
import 'package:simpul_api/simpul_api.dart';

import '../support/bills_fixtures.dart';
import '../support/fake_api.dart';

const _key = '11111111-1111-4111-8111-111111111111';

(ApiBillsRepository, FakeAdapter) _repo(Reply reply) {
  final api = SimpulApi(basePathOverride: 'http://api.test', interceptors: []);
  final adapter = FakeAdapter(reply);
  api.dio.httpClientAdapter = adapter;
  return (ApiBillsRepository(api), adapter);
}

void main() {
  test('list maps the items and the monthly total', () async {
    final (repo, adapter) = _repo(
      (_) async => FakeReply(
        200,
        recurringListJson(
          [
            recurringJson('r1', 'Internet'),
            recurringJson('r2', 'Gaji', kind: 'INCOME'),
          ],
          total: 350000,
          excludesForeign: true,
        ),
      ),
    );

    final list = await repo.list();

    expect(adapter.requests.single.path, '/recurring-items');
    expect(list.bills.map((b) => b.id), ['r1', 'r2']);
    expect(list.monthlyTotalMinor, 350000);
    expect(list.excludesForeign, isTrue);
  });

  test('create sends the item and the anchor as a calendar date', () async {
    final (repo, adapter) = _repo(
      (_) async =>
          FakeReply(201, recurringJson('r9', 'Internet', envelopeId: 'e1')),
    );

    final bill = await repo.create(
      BillInput(
        kind: BillKind.expense,
        name: 'Internet',
        amountMinor: 350000,
        accountId: 'a1',
        budgetId: 'e1',
        cycle: BillCycle.monthly,
        anchorDate: DateTime(2026, 12, 5),
      ),
    );

    final sent = adapter.requests.single;
    expect(sent.method, 'POST');
    expect(sent.path, '/recurring-items');
    expect(sent.data, {
      'kind': 'EXPENSE',
      'name': 'Internet',
      'amountMinor': 350000,
      'accountId': 'a1',
      'envelopeId': 'e1',
      'cycle': 'MONTHLY',
      'anchorDate': '2026-12-05',
    });
    expect(bill.id, 'r9');
  });

  test('setActive patches isActive', () async {
    final (repo, adapter) = _repo(
      (_) async =>
          FakeReply(200, recurringJson('r1', 'Internet', active: false)),
    );

    final bill = await repo.setActive('r1', false);

    expect(adapter.requests.single.method, 'PATCH');
    expect(adapter.requests.single.path, '/recurring-items/r1');
    expect(adapter.requests.single.data, {'isActive': false});
    expect(bill.active, isFalse);
  });

  test('update patches only what the form sends', () async {
    final (repo, adapter) = _repo(
      (_) async => FakeReply(
        200,
        recurringJson('r1', 'Internet 2', amount: 400000, envelopeId: 'e2'),
      ),
    );

    final bill = await repo.update(
      'r1',
      BillEdit(
        name: 'Internet 2',
        amountMinor: 400000,
        budgetId: 'e2',
        cycle: BillCycle.yearly,
        anchorDate: DateTime(2026, 12, 20),
      ),
    );

    final sent = adapter.requests.single;
    expect(sent.method, 'PATCH');
    expect(sent.path, '/recurring-items/r1');
    expect(sent.data, {
      'name': 'Internet 2',
      'amountMinor': 400000,
      'envelopeId': 'e2',
      'cycle': 'YEARLY',
      'anchorDate': '2026-12-20',
    });
    expect(bill.amountMinor, 400000);
  });

  test('update leaves the anchor and the Budget out when unchanged', () async {
    final (repo, adapter) = _repo(
      (_) async => FakeReply(200, recurringJson('r1', 'Internet')),
    );

    await repo.update(
      'r1',
      const BillEdit(
        name: 'Internet',
        amountMinor: 350000,
        cycle: BillCycle.monthly,
      ),
    );

    expect(adapter.requests.single.data, {
      'name': 'Internet',
      'amountMinor': 350000,
      'cycle': 'MONTHLY',
    });
  });

  test('delete calls DELETE', () async {
    final (repo, adapter) = _repo((_) async => FakeReply(204));

    await repo.delete('r1');

    expect(adapter.requests.single.method, 'DELETE');
    expect(adapter.requests.single.path, '/recurring-items/r1');
  });

  test('settle sends the key, the amount and the instant', () async {
    final (repo, adapter) = _repo(
      (_) async => FakeReply(201, settledJournalJson()),
    );

    await repo.settle(
      'r1',
      amountMinor: 360000,
      occurredAt: DateTime.utc(2026, 12, 21, 10),
      idempotencyKey: _key,
    );

    final sent = adapter.requests.single;
    expect(sent.method, 'POST');
    expect(sent.path, '/recurring-items/r1/settle');
    expect(sent.headers['Idempotency-Key'], _key);
    expect(sent.data, {
      'amountMinor': 360000,
      'occurredAt': '2026-12-21T10:00:00.000Z',
    });
  });
}
