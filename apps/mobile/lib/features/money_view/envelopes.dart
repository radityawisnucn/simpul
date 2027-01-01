import 'money_view.dart';

/// A Budget across the Wallets that hold some of it.
typedef Envelope = ({
  String key,
  String name,
  int remainingMinor,
  int limitMinor,
  bool target,
  DateTime? targetDate,
  List<GoalPart> parts,
  int? requiredPerPeriodMinor,
  String? kind,
  String? period,
  String? icon,
  String? defaultCategoryId,
  List<({String label, int remainingMinor})> cells,
});

/// What all Budgets for spending hold together, less what is overspent: the
/// one figure for "left in Budgets" (ADR-0063).
int leftInBudgets(MoneyView view) => envelopesOf(
  view,
).where((e) => !e.target).fold(0, (sum, e) => sum + e.remainingMinor);

/// One per Budget in the base currency, summed over its cells (BR-26).
/// Grouped by [BudgetView.key]: the server id, so two Budgets that share a
/// name stay apart; the sample has no ids and groups by name.
List<Envelope> envelopesOf(MoneyView view) {
  final byKey = <String, List<({String label, BudgetView budget})>>{};
  for (final w in view.wallets) {
    if (w.currency != view.currency) continue;
    for (final (label, budgets) in [
      ('${w.institutionName} · ${w.name}', w.budgets),
      for (final p in w.pockets)
        ('${w.institutionName} · ${p.name}', p.budgets),
    ]) {
      for (final b in budgets) {
        byKey.putIfAbsent(b.key, () => []).add((label: label, budget: b));
      }
    }
  }
  // A Budget has a cell only once money is in it.
  for (final b in view.budgets) {
    byKey.putIfAbsent(b.key, () => [(label: '', budget: b)]);
  }
  return [
    for (final MapEntry(:key, :value) in byKey.entries)
      (
        key: key,
        name: value.first.budget.name,
        remainingMinor: value.fold(
          0,
          (sum, c) => sum + c.budget.remainingMinor,
        ),
        limitMinor: value.fold(0, (sum, c) => sum + c.budget.limitMinor),
        target: value.any((c) => c.budget.target),
        // Envelope-level: every cell repeats it, so the first one is it.
        targetDate: value.first.budget.targetDate,
        parts: value.first.budget.parts,
        requiredPerPeriodMinor: value.first.budget.requiredPerPeriodMinor,
        kind: value.first.budget.kind,
        period: value.first.budget.period,
        icon: value.first.budget.icon,
        defaultCategoryId: value.first.budget.defaultCategoryId,
        cells: [
          for (final c in value)
            if (c.label.isNotEmpty)
              (label: c.label, remainingMinor: c.budget.remainingMinor),
        ],
      ),
  ];
}
