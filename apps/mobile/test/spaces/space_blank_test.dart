import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul_api/simpul_api.dart';

import '../record/record_robot.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_cards_cache.dart';
import '../support/pump_app.dart';

/// Wiping the cards takes a while on a device: IndexedDB, the keychain.
class _SlowWipe extends FakeCardsCache {
  _SlowWipe(this.time);

  final Duration time;

  @override
  Future<void> clear() async {
    await Future<void>.delayed(time);
    await super.clear();
  }
}

Space _space(String id, String? name, {bool ready = true}) => Space(
  (b) => b
    ..id = id
    ..name = name
    ..isSample = false
    ..isOnboarded = ready,
);

AuthSession _in(String id, {required bool ready}) => AuthSession(
  accessToken: 'b',
  user: fakeMe(isOnboarded: ready).rebuild(
    (b) => b
      ..id = id
      ..spaceName = 'Usaha',
  ),
);

void main() {
  for (final ms in [0, 50, 900]) {
    for (final (from, to) in [
      (true, false),
      (true, true),
      (false, true),
      (false, false),
    ]) {
      testWidgets('a switch from ${from ? 'Home' : 'setup'} to '
          '${to ? 'Home' : 'setup'} never ends blank, wipe $ms ms', (
        tester,
      ) async {
        final repo = FakeAuthRepository()
          ..restored = _in('s0', ready: from)
          ..spaceList = [
            _space('s0', 'Toko', ready: from),
            _space('s1', 'Usaha', ready: to),
          ]
          ..onSwitch = (id) async => _in(id, ready: to);
        await pumpApp(
          tester,
          repo,
          cardsCache: _SlowWipe(Duration(milliseconds: ms)),
        );
        await tapId(
          tester,
          from ? SemanticsIds.homeAvatarButton : SemanticsIds.setupSpaceButton,
        );
        await tester.tap(byId('${SemanticsIds.spaceItem}.s1'));
        for (var i = 0; i < 100; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(Scaffold), findsWidgets);
        expect(
          byId(
            to ? SemanticsIds.homeAvatarButton : SemanticsIds.setupNextButton,
          ),
          findsOneWidget,
        );
      });
    }
  }
}
