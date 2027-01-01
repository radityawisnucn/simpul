import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';
import 'package:simpul/features/setup/domain/setup_path.dart';
import 'package:simpul/features/setup/presentation/setup_extras.dart';

List<String> _walk(Set<SetupPick> picks) {
  final path = ['/setup/choose'];
  while (path.last != '/setup/review') {
    path.add(stepAfter(path.last, picks));
  }
  return [for (final p in path) p.split('/').last];
}

void main() {
  test('the steps are those picked, in the order of the cards', () {
    expect(_walk({SetupPick.wallets}), [
      'choose',
      'wallets',
      'pockets',
      'review',
    ]);
    // The order of picking does not matter.
    expect(_walk(SetupPick.values.reversed.toSet()), [
      'choose',
      'wallets',
      'pockets',
      'income',
      'budgets',
      'goals',
      'bills',
      'assets',
      'cards',
      'review',
    ]);
  });

  test('back goes the same way, and skipping payday skips Budgets too', () {
    const picks = {SetupPick.wallets, SetupPick.budgets, SetupPick.assets};
    expect(stepBefore('/setup/assets', picks), '/setup/budgets');
    expect(stepBefore('/setup/review', {SetupPick.wallets}), '/setup/pockets');
    expect(stepAfter('/setup/income', picks, past: true), '/setup/assets');
    expect(stepCount('/setup/assets', picks), (6, 7));
  });

  test('what is no longer picked waits and is not counted', () {
    const goal = SetupGoal(id: 'g', name: 'Liburan', targetMinor: 1);
    final draft = const SetupDraft(
      picks: {SetupPick.wallets, SetupPick.goals},
    ).saveGoal(goal);
    expect(draft.activeGoals, [goal]);
    final without = draft.copyWith(picks: {SetupPick.wallets});
    expect(without.activeGoals, isEmpty);
    expect(without.goals, [goal]);
  });

  test('a bill starts on its next day, never on a shorter one', () {
    expect(firstDue(5, DateTime(2026, 12, 29)), DateTime(2027, 1, 5));
    expect(firstDue(29, DateTime(2026, 12, 29)), DateTime(2026, 12, 29));
    // February has no 31st: the server would keep the 28th for good.
    expect(firstDue(31, DateTime(2027, 2, 3)), DateTime(2027, 3, 31));
  });
}
