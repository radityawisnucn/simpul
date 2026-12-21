Map<String, Object?> recurringJson(
  String id,
  String name, {
  String kind = 'EXPENSE',
  int amount = 350000,
  String cycle = 'MONTHLY',
  String anchor = '2026-12-01',
  String next = '2026-12-25',
  int? days = 4,
  int? monthly = 350000,
  bool active = true,
  String accountId = 'a1',
  String? envelopeId,
  String? lastSettled,
  String currency = 'IDR',
}) => {
  'id': id,
  'kind': kind,
  'name': name,
  'amountMinor': amount,
  'currency': currency,
  'accountId': accountId,
  'envelopeId': envelopeId,
  'categoryId': null,
  'cycle': cycle,
  'anchorDate': anchor,
  'nextDueDate': next,
  'daysUntilDue': active ? days : null,
  'monthlyEquivalentMinor': monthly,
  'isActive': active,
  'note': null,
  'lastSettledAt': lastSettled,
  'createdAt': '2026-12-01T10:00:00Z',
};

Map<String, Object?> recurringListJson(
  List<Map<String, Object?>> items, {
  int total = 0,
  bool excludesForeign = false,
}) => {
  'items': items,
  'currency': 'IDR',
  'monthlyTotalMinor': total,
  'monthlyTotalExcludesForeign': excludesForeign,
};

Map<String, Object?> settledJournalJson() => {
  'id': 'j1',
  'type': 'EXPENSE',
  'occurredAt': '2026-12-21T10:00:00Z',
  'note': 'Internet',
  'categoryId': null,
  'recurringItemId': 'r1',
  'postings': <Object?>[],
  'createdAt': '2026-12-21T10:00:00Z',
  'reversedAt': null,
  'reversalOf': null,
  'reversedBy': null,
  'amendsId': null,
  'amendedBy': null,
};
