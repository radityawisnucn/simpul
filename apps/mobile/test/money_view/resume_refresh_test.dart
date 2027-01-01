import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/loading.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';

/// Backgrounds the app, lets [away] pass on the fake clock, brings it back.
Future<void> _leaveAndReturn(
  WidgetTester tester,
  _Clock clock,
  Duration away,
) async {
  final binding = tester.binding;
  // The order the platform sends them in.
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    binding.handleAppLifecycleStateChanged(state);
  }
  clock.now = clock.now.add(away);
  for (final state in [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    binding.handleAppLifecycleStateChanged(state);
  }
  await tester.pump();
}

class _Clock {
  var now = DateTime(2026, 12, 22, 9);
}

Future<(FakeMoneyRepository, _Clock)> _signedIn(
  WidgetTester tester, {
  bool signedOut = false,
}) async {
  final money = FakeMoneyRepository();
  final clock = _Clock();
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = signedOut ? null : fakeSession(),
    money: money,
    overrides: [moneyClockProvider.overrideWithValue(() => clock.now)],
  );
  return (money, clock);
}

void main() {
  testWidgets('back after the threshold reloads and keeps the old figures', (
    tester,
  ) async {
    final (money, clock) = await _signedIn(tester);
    expect(money.loads, 1);

    money.gate = Completer();
    await _leaveAndReturn(tester, clock, resumeRefreshAfter);
    expect(money.loads, 2);
    // Still loading: the figures stay on screen, no skeleton over them.
    expect(byId(SemanticsIds.homeTotalText), findsOneWidget);
    expect(find.byType(Loading), findsNothing);

    money.gate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('a short break does not reload', (tester) async {
    final (money, clock) = await _signedIn(tester);
    await _leaveAndReturn(
      tester,
      clock,
      resumeRefreshAfter - const Duration(seconds: 1),
    );
    expect(money.loads, 1);
  });

  testWidgets('signed out loads nothing on resume', (tester) async {
    final (money, clock) = await _signedIn(tester, signedOut: true);
    await _leaveAndReturn(tester, clock, const Duration(hours: 1));
    expect(money.loads, 0);
  });
}
