import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';
import 'package:simpul/features/setup/presentation/setup_controller.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

FakeAuthRepository _newUser() =>
    FakeAuthRepository()..restored = fakeSession(isOnboarded: false);

SetupDraft _draft(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(byId(SemanticsIds.setupNextButton)),
).read(setupControllerProvider);

/// Payday comes after the Wallets (ADR-0069).
Future<void> _income(WidgetTester tester) async {
  await pumpApp(tester, _newUser());
  final container = ProviderScope.containerOf(
    tester.element(byId(SemanticsIds.setupNextButton)),
  );
  container
      .read(setupControllerProvider.notifier)
      .apply(
        (d) => d.saveWallet(
          const SetupWallet(
            id: 'w1',
            name: 'Gaji',
            institutionCode: 'bca',
            institutionName: 'BCA',
            type: WalletType.bank,
            currency: 'IDR',
            budgeted: true,
            balanceMinor: 2000000,
          ),
        ),
      );
  await openPath(tester, '/setup/income');
}

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a user who is not onboarded is asked what to set up', (
    tester,
  ) async {
    await pumpApp(tester, _newUser());

    expect(byId('${SemanticsIds.setupPickItem}.goals'), findsOneWidget);
  });

  testWidgets('frequency and payday are kept in the draft', (tester) async {
    await _income(tester);
    expect(_draft(tester).monthDay, 25);

    await _tap(tester, '${SemanticsIds.setupDayItem}.28');
    expect(_draft(tester).monthDay, 28);
    // Payday does not ask for a currency.
    expect(byId(SemanticsIds.setupCurrencyButton), findsNothing);

    // Weekly asks for a weekday, daily for nothing.
    await _tap(tester, '${SemanticsIds.setupFrequencyItem}.weekly');
    expect(byId('${SemanticsIds.setupDayItem}.28'), findsNothing);
    await _tap(tester, '${SemanticsIds.setupWeekdayItem}.5');
    expect(_draft(tester).weekday, DateTime.friday);
    await _tap(tester, '${SemanticsIds.setupFrequencyItem}.daily');
    expect(byId('${SemanticsIds.setupWeekdayItem}.5'), findsNothing);
    expect(_draft(tester).frequency, Frequency.daily);
  });

  testWidgets('every two weeks shows the next 14 days, no picker', (
    tester,
  ) async {
    await _income(tester);
    await _tap(tester, '${SemanticsIds.setupFrequencyItem}.biweekly');
    expect(byId('${SemanticsIds.setupDateItem}.14'), findsOneWidget);
    expect(byId('${SemanticsIds.setupDateItem}.15'), findsNothing);

    // Next waits for a date.
    await _tap(tester, SemanticsIds.setupNextButton);
    expect(byId(SemanticsIds.setupNextButton), findsOneWidget);
    expect(find.text('Kapan kamu gajian?'), findsOneWidget);

    await _tap(tester, '${SemanticsIds.setupDateItem}.3');
    expect(find.byType(DatePickerDialog), findsNothing);
    final now = DateTime.now();
    expect(
      _draft(tester).biweeklyDate,
      DateTime(now.year, now.month, now.day + 2),
    );
    await _tap(tester, SemanticsIds.setupNextButton);
    expect(find.text('Kapan kamu gajian?'), findsNothing);
  });

  testWidgets('next leaves payday for the Budgets', (tester) async {
    await _income(tester);
    await _tap(tester, '${SemanticsIds.setupDayItem}.10');
    await _tap(tester, SemanticsIds.setupNextButton);
    expect(find.text('Kapan kamu gajian?'), findsNothing);
    expect(byId(SemanticsIds.setupBudgetAddButton), findsOneWidget);
  });

  testWidgets('setup can be left by logging out', (tester) async {
    final repo = _newUser();
    await pumpApp(tester, repo);

    await _tap(tester, SemanticsIds.setupLogoutButton);

    expect(repo.logoutCalls, 1);
    expect(byId(SemanticsIds.welcomeTryDemoButton), findsOneWidget);
  });
}
