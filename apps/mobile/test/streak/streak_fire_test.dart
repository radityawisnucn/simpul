import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/knot_art.dart';
import 'package:simpul/core/design/svg_path.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/core/sound.dart';
import 'package:simpul/features/streak/domain/streak.dart';
import 'package:simpul/features/streak/presentation/flame.dart';
import 'package:simpul/features/streak/presentation/knot_flame.dart';
import 'package:simpul/features/streak/presentation/streak_provider.dart';
import 'package:simpul/features/streak/presentation/streak_seen.dart';

import '../record/record_robot.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/fake_sound.dart';
import '../support/pump_app.dart';

final _now = DateTime.now();
List<DateTime> _days(int count, {int from = 0}) => [
  for (var i = from; i < from + count; i++)
    DateTime(_now.year, _now.month, _now.day - i),
];

/// The vibrations asked for, in order.
List<String> _feel(WidgetTester tester) {
  final felt = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        felt.add('${call.arguments}'.split('.').last);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return felt;
}

Future<(FakeSound, FakeMoneyRepository, ProviderContainer)> _start(
  WidgetTester tester,
  List<DateTime> recorded, {
  Map<String, String> stored = const {},
}) async {
  FlutterSecureStorage.setMockInitialValues({...stored});
  final sound = FakeSound();
  final money = FakeMoneyRepository()..recorded = recorded;
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    money: money,
    overrides: [soundPlayerProvider.overrideWithValue(sound)],
  );
  return (
    sound,
    money,
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp))),
  );
}

void main() {
  final id = fakeMe().id;

  test('cold, the flame is the logo', () {
    final logo = svgPath(KnotPaths.knot.$2).getBounds();
    final cold = KnotFlame.path(heat: 0, grown: 1).getBounds();
    expect(cold.width, closeTo(logo.width, 1.5));
    expect(cold.height, closeTo(logo.height, 1.5));
    expect(cold.bottom, closeTo(0, 1));
  });

  test('a level reaches further than the one before', () {
    double height(StreakLevel l) =>
        KnotFlame.path(grown: flameGrown(l)).getBounds().height;
    expect(height(StreakLevel.flame), greaterThan(height(StreakLevel.spark)));
    expect(height(StreakLevel.blaze), greaterThan(height(StreakLevel.flame)));
  });

  test('the flicker comes round without a jump', () {
    Rect at(double t) => KnotFlame.path(grown: 1, t: t, life: 1).getBounds();
    expect(at(0).top, closeTo(at(1).top, 0.01));
    expect(at(0).right, closeTo(at(1).right, 0.01));
    expect(at(0.3), isNot(at(0)));
  });

  testWidgets('a new level is played once: pulls, burst and sound', (
    tester,
  ) async {
    final felt = _feel(tester);
    final (sound, _, container) = await _start(tester, _days(8));
    await tapId(tester, SemanticsIds.homeStreakButton);

    expect(sound.prepared, [Sounds.streakUp], reason: 'inside the touch');
    expect(sound.played, [(Sounds.streakUp, 1.122)]);
    expect(
      felt.where((f) => f == 'selectionClick' || f == 'heavyImpact').toList(),
      ['selectionClick', 'selectionClick', 'selectionClick', 'heavyImpact'],
    );
    expect(byId(SemanticsIds.streakLevelText), findsOneWidget);
    expect(container.read(streakSeenProvider), (level: StreakLevel.flame));

    await tapId(tester, SemanticsIds.streakCloseButton);
    await tapId(tester, SemanticsIds.homeStreakButton);
    expect(sound.played, hasLength(1));
    expect(byId(SemanticsIds.streakLevelText), findsNothing);
  });

  testWidgets('the first flame is lit, not grown', (tester) async {
    await _start(tester, _days(1));
    await tapId(tester, SemanticsIds.homeStreakButton);
    expect(textIn(SemanticsIds.streakLevelText, 'Apimu menyala!'), findsOne);
  });

  testWidgets('what was celebrated is known the next time the app starts', (
    tester,
  ) async {
    final (sound, _, _) = await _start(
      tester,
      _days(8),
      stored: {'streak_level_$id': 'flame'},
    );
    await tapId(tester, SemanticsIds.homeStreakButton);
    expect(sound.played, isEmpty);
  });

  testWidgets('a streak that ended is celebrated again when it returns', (
    tester,
  ) async {
    final (sound, _, container) = await _start(
      tester,
      _days(1),
      stored: {'streak_level_$id': 'blaze'},
    );
    await tapId(tester, SemanticsIds.homeStreakButton);
    expect(sound.played, isEmpty, reason: 'going down is no feast');
    expect(container.read(streakSeenProvider), (level: StreakLevel.spark));
  });

  testWidgets('with sounds off it is felt but not heard', (tester) async {
    final felt = _feel(tester);
    final (sound, _, _) = await _start(
      tester,
      _days(8),
      stored: {'sound_off': 'true'},
    );
    await tapId(tester, SemanticsIds.homeStreakButton);
    expect(sound.prepared, isEmpty);
    expect(sound.played, isEmpty);
    expect(felt, contains('heavyImpact'));
  });

  testWidgets('the switch in Settings keeps sounds off', (tester) async {
    await _start(tester, const []);
    await openPath(tester, '/settings');
    await tapId(tester, SemanticsIds.settingsSoundSwitch);
    expect(await const FlutterSecureStorage().read(key: 'sound_off'), 'true');
    await tapId(tester, SemanticsIds.settingsSoundSwitch);
    expect(await const FlutterSecureStorage().read(key: 'sound_off'), isNull);
  });

  testWidgets('with reduced motion the level changes at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final (sound, _, _) = await _start(tester, _days(8));
    await tapId(tester, SemanticsIds.homeStreakButton);
    expect(sound.played, hasLength(1));
    expect(byId(SemanticsIds.streakLevelText), findsOneWidget);
    await tapId(tester, SemanticsIds.streakFlameButton);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a touch stirs the flame, which comes to rest', (tester) async {
    final felt = _feel(tester);
    await _start(tester, _days(3), stored: {'streak_level_$id': 'spark'});
    await tapId(tester, SemanticsIds.homeStreakButton);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.tap(byId(SemanticsIds.streakFlameButton));
    await tester.pump();
    expect(felt.last, 'lightImpact');
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('without a streak the knot stays the logo', (tester) async {
    await _start(tester, const []);
    await openPath(tester, '/streak');
    expect(byId(SemanticsIds.streakFlameButton), findsNothing);
  });

  testWidgets('leaving before the flame goes up keeps it for next time', (
    tester,
  ) async {
    final (sound, _, container) = await _start(tester, _days(8));
    await tester.tap(byId(SemanticsIds.homeStreakButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(byId(SemanticsIds.streakCloseButton));
    await tester.pumpAndSettle();
    expect(sound.played, isEmpty);
    expect(container.read(streakSeenProvider), (level: null));
  });

  testWidgets('the first record of the day lights the chip', (tester) async {
    final felt = _feel(tester);
    final (_, money, container) = await _start(tester, _days(3, from: 1));
    Flame flame() => tester.widget(
      find.descendant(
        of: byId(SemanticsIds.homeStreakButton),
        matching: find.byType(Flame),
      ),
    );
    expect(flame().lit, isFalse);
    money.recorded = _days(4);
    container.invalidate(streakProvider);
    await tester.pumpAndSettle();
    expect(flame().lit, isTrue);
    expect(felt, ['mediumImpact']);
  });
}
