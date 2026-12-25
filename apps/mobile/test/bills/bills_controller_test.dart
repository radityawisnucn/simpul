import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul/features/bills/data/bills_repository.dart';
import 'package:simpul/features/bills/domain/bill.dart';
import 'package:simpul/features/bills/presentation/bills_controller.dart';
import 'package:simpul/features/money/data/money_repository.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_bills_repository.dart';
import '../support/fake_money_repository.dart';

final _timeout = DioException.connectionTimeout(
  timeout: const Duration(seconds: 1),
  requestOptions: RequestOptions(path: '/recurring-items/b1/settle'),
);

Bill _bill(String id, {DateTime? due, bool active = true}) => Bill(
  id: id,
  name: id,
  kind: BillKind.expense,
  amountMinor: 100000,
  cycle: BillCycle.monthly,
  nextDue: due ?? DateTime(2026, 12, 20),
  active: active,
);

ProviderContainer _container(
  FakeBillsRepository repo, {
  String? user = 'u1',
  FakeMoneyRepository? money,
}) {
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      serverUserProvider.overrideWithValue(user),
      billsApiRepositoryProvider.overrideWithValue(repo),
      if (money != null) moneyRepositoryProvider.overrideWithValue(money),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

final _on = DateTime(2026, 12, 21);

void main() {
  test('a server user gets the list and the total', () async {
    final repo = FakeBillsRepository(bills: [_bill('b1')])
      ..monthlyTotalMinor = 100000;
    final state = await _container(repo).read(billsProvider.future);

    expect(state.bills.map((b) => b.id), ['b1']);
    expect(state.monthlyTotalMinor, 100000);
  });

  test('nobody on the server and no sample reads nothing', () async {
    final repo = FakeBillsRepository(bills: [_bill('b1')]);
    final state = await _container(repo, user: null).read(billsProvider.future);

    expect(state.bills, isEmpty);
    expect(repo.lists, 0);
  });

  test('a demo on sample data gets the sample and never the server', () async {
    final repo = FakeBillsRepository();
    final container = _container(repo, user: null);
    container.read(sampleDataProvider.notifier).use();
    final state = await container.read(billsProvider.future);

    expect(state.bills.map((b) => b.id), contains('internet'));
    expect(state.paidInMonth(DateTime.now()), 270000);
    expect(repo.lists, 0);
  });

  test('a settled bill reads the money again', () async {
    final money = FakeMoneyRepository();
    final container = _container(
      FakeBillsRepository(bills: [_bill('b1')]),
      money: money,
    );
    container.listen(serverMoneyProvider('u1'), (_, _) {});
    await container.read(serverMoneyProvider('u1').future);
    await container.read(billsProvider.future);

    await container
        .read(billsProvider.notifier)
        .settle(_bill('b1'), 100000, _on);
    await container.read(serverMoneyProvider('u1').future);

    expect(money.loads, 2);
  });

  test('a settle that may have committed reads the money again', () async {
    final money = FakeMoneyRepository();
    final repo = FakeBillsRepository(bills: [_bill('b1')])
      ..settleError = _timeout;
    final container = _container(repo, money: money);
    container.listen(serverMoneyProvider('u1'), (_, _) {});
    await container.read(serverMoneyProvider('u1').future);
    await container.read(billsProvider.future);

    await expectLater(
      container.read(billsProvider.notifier).settle(_bill('b1'), 100000, _on),
      throwsA(isA<DioException>()),
    );
    await container.read(serverMoneyProvider('u1').future);

    expect(money.loads, 2);
  });

  test('settle replays the same key and instant after a failure', () async {
    final repo = FakeBillsRepository(bills: [_bill('b1')]);
    final container = _container(repo);
    final c = container.read(billsProvider.notifier);
    await container.read(billsProvider.future);
    final bill = _bill('b1');

    repo.settleError = _timeout;
    await expectLater(
      c.settle(bill, 100000, _on),
      throwsA(isA<DioException>()),
    );
    repo.settleError = null;
    await c.settle(bill, 100000, _on);

    expect(repo.calls, hasLength(2));
    expect(repo.calls[1].key, repo.calls[0].key);
    expect(repo.calls[1].at, repo.calls[0].at);
  });

  test('a changed amount gets a new key', () async {
    final repo = FakeBillsRepository(bills: [_bill('b1')]);
    final container = _container(repo);
    final c = container.read(billsProvider.notifier);
    await container.read(billsProvider.future);
    final bill = _bill('b1');

    repo.settleError = _timeout;
    await expectLater(c.settle(bill, 100000, _on), throwsA(anything));
    await expectLater(c.settle(bill, 90000, _on), throwsA(anything));

    expect(repo.calls[1].key, isNot(repo.calls[0].key));
  });

  test('a settled bill moves on and the list is read again', () async {
    final repo = FakeBillsRepository(bills: [_bill('b1')]);
    final container = _container(repo);
    final c = container.read(billsProvider.notifier);
    await container.read(billsProvider.future);

    await c.settle(_bill('b1'), 100000, _on);

    final state = container.read(billsProvider).value!;
    expect(state.bills.single.nextDue, DateTime(2027, 1, 20));
    expect(repo.lists, 2);
  });

  test('a paused item reloads the list and rethrows', () async {
    final repo = FakeBillsRepository(bills: [_bill('b1')]);
    final container = _container(repo);
    final c = container.read(billsProvider.notifier);
    await container.read(billsProvider.future);
    repo.bills = [_bill('b1', active: false)];
    repo.settleError = problemError(409, 'RECURRING_PAUSED');

    await expectLater(
      c.settle(_bill('b1'), 100000, _on),
      throwsA(isA<DioException>()),
    );

    expect(container.read(billsProvider).value!.bills.single.active, isFalse);
  });

  test(
    'create, pause and remove go to the repository and the list follows',
    () async {
      final repo = FakeBillsRepository();
      final container = _container(repo);
      final c = container.read(billsProvider.notifier);
      await container.read(billsProvider.future);

      await c.create(
        BillInput(
          kind: BillKind.expense,
          name: 'Gym',
          amountMinor: 200000,
          accountId: 'a1',
          cycle: BillCycle.monthly,
          anchorDate: DateTime(2026, 12, 28),
        ),
      );
      final made = container.read(billsProvider).value!.bills.single;
      await c.setActive(made, false);
      expect(container.read(billsProvider).value!.bills.single.active, isFalse);
      await c.remove(made);

      expect(container.read(billsProvider).value!.bills, isEmpty);
    },
  );

  group('when the list cannot be read again after a write that worked', () {
    Future<(FakeBillsRepository, ProviderContainer, BillsController)> ready(
      List<Bill> bills,
    ) async {
      final repo = FakeBillsRepository(bills: bills);
      final container = _container(repo);
      await container.read(billsProvider.future);
      repo.listError = Exception('offline');
      return (repo, container, container.read(billsProvider.notifier));
    }

    test('a settle is not an error and the bill moves on', () async {
      final (_, container, c) = await ready([_bill('b1')]);

      await c.settle(_bill('b1'), 100000, _on);

      final state = container.read(billsProvider).value!;
      expect(state.bills.single.nextDue, DateTime(2027, 1, 20));
      expect(state.paidInMonth(_on), 100000);
    });

    test('a created item is kept', () async {
      final (_, container, c) = await ready([]);

      await c.create(
        BillInput(
          kind: BillKind.expense,
          name: 'Gym',
          amountMinor: 200000,
          accountId: 'a1',
          cycle: BillCycle.monthly,
          anchorDate: DateTime(2026, 12, 28),
        ),
      );

      expect(container.read(billsProvider).value!.bills.single.name, 'Gym');
    });

    test('a pause and a delete are kept', () async {
      final (_, container, c) = await ready([_bill('b1'), _bill('b2')]);

      await c.setActive(_bill('b1'), false);
      await c.remove(_bill('b2'));

      final bills = container.read(billsProvider).value!.bills;
      expect(bills.map((b) => b.id), ['b1']);
      expect(bills.single.active, isFalse);
    });
  });
}
