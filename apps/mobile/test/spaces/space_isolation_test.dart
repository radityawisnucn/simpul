import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul/features/auth/presentation/session_controller.dart';
import 'package:simpul/features/bills/domain/bill.dart';
import 'package:simpul/features/bills/presentation/bills_controller.dart';
import 'package:simpul/features/wealth/domain/asset.dart';
import 'package:simpul/features/wealth/presentation/wealth_controller.dart';

import '../record/record_robot.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_bills_repository.dart';
import '../support/fake_wealth_repository.dart';
import '../support/pump_app.dart';

final _other = AuthSession(
  accessToken: 'b',
  user: fakeMe().rebuild(
    (b) => b
      ..id = 's1'
      ..spaceName = 'Usaha',
  ),
);

void main() {
  testWidgets('bills and assets of the Space left behind are gone at once', (
    tester,
  ) async {
    final bills = FakeBillsRepository(
      bills: [
        Bill(
          id: 'listrik',
          name: 'Listrik',
          kind: BillKind.expense,
          amountMinor: 1000,
          cycle: BillCycle.monthly,
          nextDue: DateTime(2026, 12, 9),
          monthlyEquivalentMinor: 1000,
        ),
      ],
    );
    final wealth = FakeWealthRepository(
      assets: [
        Asset(
          id: 'emas',
          version: 1,
          klass: AssetClass.gold,
          name: 'Emas',
          quantity: '1',
          currentPrice: '1000',
          currency: 'IDR',
          priceUpdatedAt: DateTime(2026, 12, 7),
          valueMinor: 1000,
        ),
      ],
    );
    final auth = FakeAuthRepository()
      ..restored = fakeSession()
      ..onSwitch = (_) async => _other;
    await pumpApp(tester, auth, bills: bills, wealth: wealth);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    String? user() => container.read(sessionUserProvider);
    container
      ..listen(billsProvider(user()), (_, _) {})
      ..listen(assetsProvider(user()), (_, _) {});
    await tester.pumpAndSettle();
    final before = (bills.lists, wealth.lists);
    expect(container.read(billsProvider(user())).value!.bills, hasLength(1));
    expect(container.read(assetsProvider(user())).value, hasLength(1));

    bills.gate = Completer();
    wealth.gate = Completer();
    await container.read(sessionControllerProvider.notifier).switchSpace('s1');
    container
      ..listen(billsProvider(user()), (_, _) {})
      ..listen(assetsProvider(user()), (_, _) {});
    await tester.pump();

    expect(container.read(billsProvider(user())).hasValue, isFalse);
    expect(container.read(assetsProvider(user())).hasValue, isFalse);
    // Only the new Space asked.
    expect((bills.lists, wealth.lists), (before.$1 + 1, before.$2 + 1));
    bills
      ..listError = StateError('down')
      ..gate!.complete();
    wealth.gate!.complete();
    await tester.pumpAndSettle();
    expect(container.read(billsProvider(user())).hasValue, isFalse);
  });

  testWidgets('a sheet closed while a Space is made still opens the Space', (
    tester,
  ) async {
    final auth = FakeAuthRepository()
      ..restored = fakeSession()
      ..createGate = Completer();
    final asked = <String>[];
    auth.onSwitch = (id) async {
      asked.add(id);
      return _other;
    };
    await pumpApp(tester, auth);
    await tapId(tester, SemanticsIds.homeAvatarButton);
    await tapId(tester, SemanticsIds.spaceNewButton);
    await enter(tester, SemanticsIds.spaceNameInput, 'Usaha');
    await tester.tap(byId(SemanticsIds.spaceCreateButton));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(byId(SemanticsIds.spaceNameInput), findsNothing);

    auth.createGate!.complete();
    await tester.pumpAndSettle();
    expect(asked, ['space-Usaha']);
  });
}
