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

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a user who is not onboarded lands on setup step 1', (
    tester,
  ) async {
    await pumpApp(tester, _newUser());

    expect(find.text('Kapan kamu gajian?'), findsOneWidget);
  });

  testWidgets('currency, frequency and payday are kept in the draft', (
    tester,
  ) async {
    await pumpApp(tester, _newUser());
    expect(_draft(tester).monthDay, 25);

    await _tap(tester, '${SemanticsIds.setupDayItem}.28');
    await _tap(tester, SemanticsIds.setupCurrencyButton);
    expect(_draft(tester).monthDay, 28);
    expect(_draft(tester).currency, 'USD');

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
    await pumpApp(tester, _newUser());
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

  testWidgets('next leaves step 1', (tester) async {
    await pumpApp(tester, _newUser());
    await _tap(tester, '${SemanticsIds.setupDayItem}.10');
    await _tap(tester, SemanticsIds.setupNextButton);
    expect(byId(SemanticsIds.setupNextButton), findsNothing);
  });

  testWidgets('setup can be left by logging out', (tester) async {
    final repo = _newUser();
    await pumpApp(tester, repo);

    await _tap(tester, SemanticsIds.setupLogoutButton);

    expect(repo.logoutCalls, 1);
    expect(byId(SemanticsIds.welcomeTryDemoButton), findsOneWidget);
  });
}
