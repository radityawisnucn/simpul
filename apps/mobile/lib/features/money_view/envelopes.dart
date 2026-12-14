import 'money_view.dart';

/// A Budget across the Wallets that hold some of it.
typedef Envelope = ({
  String name,
  int remainingMinor,
  int limitMinor,
  bool target,
  List<({String label, int remainingMinor})> cells,
});

/// One per Budget name in the base currency, summed over its cells (BR-26).
List<Envelope> envelopesOf(MoneyView view) {
  final byName = <String, List<({String label, BudgetView budget})>>{};
  for (final w in view.wallets) {
    if (w.currency != view.currency) continue;
    for (final (label, budgets) in [
      ('${w.institutionName} · ${w.name}', w.budgets),
      for (final p in w.pockets)
        ('${w.institutionName} · ${p.name}', p.budgets),
    ]) {
      for (final b in budgets) {
        byName.putIfAbsent(b.name, () => []).add((label: label, budget: b));
      }
    }
  }
  return [
    for (final MapEntry(:key, :value) in byName.entries)
      (
        name: key,
        remainingMinor: value.fold(
          0,
          (sum, c) => sum + c.budget.remainingMinor,
        ),
        limitMinor: value.fold(0, (sum, c) => sum + c.budget.limitMinor),
        target: value.any((c) => c.budget.target),
        cells: [
          for (final c in value)
            (label: c.label, remainingMinor: c.budget.remainingMinor),
        ],
      ),
  ];
}
