Map<String, Object?> money(int minor, [String currency = 'IDR']) => {
  'amountMinor': minor,
  'currency': currency,
};

Map<String, Object?> accountJson(
  String id,
  String name, {
  String? parent,
  int balance = 0,
  bool budgeted = true,
  bool archived = false,
  String currency = 'IDR',
  List<Map<String, Object?>>? pockets,
  List<Map<String, Object?>>? cells,
}) => {
  'id': id,
  'parentAccountId': parent,
  'name': name,
  'type': 'BANK',
  'institutionCode': 'jago',
  'institutionName': 'Jago',
  'currency': currency,
  'isBudgeted': budgeted,
  'balance': money(balance, currency),
  'color': '#000000',
  'sortOrder': 0,
  'isArchived': archived,
  'version': 0,
  'createdAt': '2026-12-14T10:00:00Z',
  'pockets': ?pockets,
  'cells': ?cells,
};

Map<String, Object?> cellJson(String envelopeId, int balance) => {
  'envelopeId': envelopeId,
  'balance': money(balance),
};

Map<String, Object?> envelopeJson(
  String id,
  String name, {
  bool system = false,
  String? kind = 'NEEDS',
  int? limit,
  int? target,
  String? targetDate,
  int? required,
  List<Map<String, Object?>> parts = const [],
  int total = 0,
  bool archived = false,
  String? category,
}) => {
  'id': id,
  'name': name,
  'isSystem': system,
  'kind': system ? null : kind,
  'icon': 'wallet',
  'color': '#34C759',
  'budgetPeriod': limit == null ? 'NONE' : 'MONTHLY',
  'budgetLimitMinor': limit,
  'targetMinor': target,
  'targetDate': targetDate,
  'targetParts': parts,
  'defaultCategoryId': category,
  'sortOrder': 0,
  'isArchived': archived,
  'version': 0,
  'createdAt': '2026-12-14T10:00:00Z',
  'total': money(total),
  'overspent': false,
  'window': {
    'period': limit == null ? 'NONE' : 'MONTHLY',
    'start': '2026-12-01',
    'end': '2026-12-31',
  },
  'spentMinor': 0,
  'remainingMinor': limit,
  'requiredPerPeriodMinor': required,
};

Map<String, Object?> accountListJson(
  List<Map<String, Object?>> wallets, {
  int? grandTotal,
  Map<String, Object?>? fx,
}) => {
  'groups': [
    {
      'institutionCode': 'jago',
      'institutionName': 'Jago',
      'accounts': wallets,
      'subtotals': <Object?>[],
    },
  ],
  'totals': <Object?>[],
  'grandTotal': grandTotal == null ? null : money(grandTotal),
  'fx': fx,
};

Map<String, Object?> envelopeListJson(
  List<Map<String, Object?>> items, {
  int total = 0,
}) => {'items': items, 'total': money(total)};

Map<String, Object?> currentBudgetJson({
  int safePerDay = 118000,
  int incomeDue = 1500000,
  Map<String, int> spent = const {},
}) => {
  'period': {
    'start': '2026-12-01',
    'end': '2026-12-31',
    'frequency': 'MONTHLY',
  },
  'currency': 'IDR',
  'freeFundsTotalMinor': 0,
  'safeToSpendPerDayMinor': safePerDay,
  'projection': {
    'expectedLeftMinor': 0,
    'incomeDueMinor': incomeDue,
    'billsDueMinor': 0,
  },
  'envelopes': [
    for (final e in spent.entries)
      {
        'id': e.key,
        'name': e.key,
        'kind': 'NEEDS',
        'totalMinor': 0,
        'window': {
          'period': 'MONTHLY',
          'start': '2026-12-01',
          'end': '2026-12-31',
        },
        'limitMinor': 300000,
        'spentMinor': e.value,
        'remainingMinor': 300000 - e.value,
        'overspentCells': <Object?>[],
        'requiredPerPeriodMinor': null,
      },
  ],
};

Map<String, Object?> reportSummaryJson({
  int inflow = 8500000,
  int outflow = 5230000,
  int excluded = 0,
  bool approximated = false,
}) => {
  'approximated': approximated,
  'foreignCurrencyExcluded': excluded > 0,
  'excludedJournalCount': excluded,
  'currency': 'IDR',
  'period': {'start': '2026-12-01', 'end': '2026-12-31'},
  'netWorthMinor': 0,
  'periodInflowMinor': inflow,
  'periodOutflowMinor': outflow,
  'freeFundsTotalMinor': 0,
};

Map<String, Object?> postingJson(
  String accountId,
  String? envelopeId,
  int amount, [
  String currency = 'IDR',
]) => {
  'accountId': accountId,
  'envelopeId': envelopeId,
  'amountMinor': amount,
  'currency': currency,
};

Map<String, Object?> journalItemJson(
  String id,
  String type,
  List<Map<String, Object?>> postings, {
  String at = '2026-12-15T10:00:00Z',
  String? note,
  String? reversedAt,
  String? reversalOf,
  int? originalAmountMinor,
  int? balance,
}) => {
  'id': id,
  'type': type,
  'occurredAt': at,
  'note': note,
  'postings': postings,
  'reversedAt': reversedAt,
  'reversalOf': reversalOf,
  'originalAmountMinor': originalAmountMinor,
  'originalCurrency': originalAmountMinor == null ? null : 'IDR',
  'runningBalanceMinor': balance,
};

Map<String, Object?> journalListJson(List<Map<String, Object?>> items) => {
  'items': items,
  'nextCursor': null,
};

Map<String, Object?> journalDetailJson(
  String id,
  String type,
  List<Map<String, Object?>> postings, {
  String at = '2026-12-15T10:00:00Z',
  String? note,
  String? reversedAt,
  String? amendedBy,
  String? category,
}) => {
  'id': id,
  'type': type,
  'occurredAt': at,
  'note': note,
  'categoryId': category,
  'recurringItemId': null,
  'fxRate': null,
  'postings': postings,
  'createdAt': at,
  'reversedAt': reversedAt,
  'reversalOf': null,
  'reversedBy': null,
  'amendsId': null,
  'amendedBy': amendedBy,
};
