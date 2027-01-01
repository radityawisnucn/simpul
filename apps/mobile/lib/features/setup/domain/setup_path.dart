import 'setup_draft.dart';

/// Every step of setup in its order (ADR-0069); null belongs to no choice.
const setupSteps = <(String, SetupPick?)>[
  ('/setup/choose', null),
  ('/setup/wallets', null),
  ('/setup/pockets', null),
  ('/setup/income', SetupPick.budgets),
  ('/setup/budgets', SetupPick.budgets),
  ('/setup/goals', SetupPick.goals),
  ('/setup/bills', SetupPick.bills),
  ('/setup/assets', SetupPick.assets),
  ('/setup/cards', SetupPick.cards),
  ('/setup/review', null),
];

int _at(String step) => setupSteps.indexWhere((s) => s.$1 == step);

/// The step after [step] for what was picked. [past] leaves out the other
/// steps of that choice too: payday is skipped together with its Budgets.
String stepAfter(String step, Set<SetupPick> picks, {bool past = false}) {
  final own = setupSteps[_at(step)].$2;
  return setupSteps
      .skip(_at(step) + 1)
      .firstWhere(
        (s) => (s.$2 == null || picks.contains(s.$2)) && !(past && s.$2 == own),
      )
      .$1;
}

String stepBefore(String step, Set<SetupPick> picks) => setupSteps
    .take(_at(step))
    .lastWhere((s) => s.$2 == null || picks.contains(s.$2))
    .$1;

/// Which one [step] is of how many, for a screen reader.
(int, int) stepCount(String step, Set<SetupPick> picks) {
  final mine = [
    for (final (path, pick) in setupSteps)
      if (pick == null || picks.contains(pick) || path == step) path,
  ];
  return (mine.indexOf(step) + 1, mine.length);
}
