import 'package:simpul_api/simpul_api.dart' as api;

import '../domain/bill.dart';

BillCycle cycleOf(api.RecurringCycle c) => switch (c) {
  api.RecurringCycle.WEEKLY => BillCycle.weekly,
  api.RecurringCycle.BIWEEKLY => BillCycle.biweekly,
  api.RecurringCycle.QUARTERLY => BillCycle.quarterly,
  api.RecurringCycle.YEARLY => BillCycle.yearly,
  _ => BillCycle.monthly,
};

api.RecurringCycle apiCycleOf(BillCycle c) => switch (c) {
  BillCycle.weekly => api.RecurringCycle.WEEKLY,
  BillCycle.biweekly => api.RecurringCycle.BIWEEKLY,
  BillCycle.monthly => api.RecurringCycle.MONTHLY,
  BillCycle.quarterly => api.RecurringCycle.QUARTERLY,
  BillCycle.yearly => api.RecurringCycle.YEARLY,
};

/// A calendar date from the server, with no time zone to shift it.
DateTime _day(api.Date d) => DateTime(d.year, d.month, d.day);

Bill billOf(api.RecurringItem i) => Bill(
  id: i.id,
  name: i.name,
  kind: i.kind == api.RecurringKind.INCOME ? BillKind.income : BillKind.expense,
  amountMinor: i.amountMinor,
  cycle: cycleOf(i.cycle),
  nextDue: _day(i.nextDueDate),
  anchorDay: i.anchorDate.day,
  accountId: i.accountId,
  budgetId: i.envelopeId,
  active: i.isActive,
  monthlyEquivalentMinor: i.monthlyEquivalentMinor,
  lastSettledAt: i.lastSettledAt,
  currency: i.currency.name,
  categoryId: i.categoryId,
  note: i.note,
);
