import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

import '../../../core/api_client.dart';
import '../domain/setup_draft.dart';

abstract interface class OnboardingRepository {
  /// Sends the whole draft at once. The server saves all of it or none, so a
  /// retry with the same [idempotencyKey] after a timeout cannot create twice.
  /// [now] fixes the clock the body is built from, so a retry sends the same
  /// body. Failures are the generated client's `DioException`. Answers with
  /// the server's id of each Wallet and Pocket of the draft.
  Future<Map<String, String>> complete(
    SetupDraft draft, {
    required String locale,
    required String idempotencyKey,
    required DateTime now,
  });

  /// Sets a demo user up with the sample data and marks them onboarded
  /// (FR-ONB-14). There is no body, so every retry may reuse one
  /// [idempotencyKey].
  Future<void> seedSample({required String idempotencyKey});
}

class ApiOnboardingRepository implements OnboardingRepository {
  ApiOnboardingRepository(this._api);

  final SimpulApi _api;

  @override
  Future<Map<String, String>> complete(
    SetupDraft draft, {
    required String locale,
    required String idempotencyKey,
    required DateTime now,
  }) async {
    final answer = await _api.getOnboardingApi().completeOnboarding(
      idempotencyKey: idempotencyKey,
      onboardingComplete: buildCompleteRequest(draft, locale: locale, now: now),
    );
    return {for (final a in answer.data!.accounts) a.clientRef: a.id};
  }

  @override
  Future<void> seedSample({required String idempotencyKey}) async {
    await _api.getOnboardingApi().seedSampleData(
      idempotencyKey: idempotencyKey,
    );
  }
}

/// The wizard draft as `POST /onboarding/complete` (D-75 item 2).
///
/// [locale] is a language code: `en` stays English, anything else is `id`.
/// [now] picks the income anchor; the caller fixes it per attempt.
OnboardingComplete buildCompleteRequest(
  SetupDraft draft, {
  required String locale,
  required DateTime now,
}) {
  final period = switch (draft.frequency) {
    Frequency.daily => BudgetPeriod.DAILY,
    Frequency.weekly || Frequency.biweekly => BudgetPeriod.WEEKLY,
    Frequency.monthly => BudgetPeriod.MONTHLY,
  };

  // Budgets of one name (any case) on several leaves are one envelope.
  final byName = <String, List<SetupBudget>>{};
  for (final b in draft.activeBudgets) {
    byName.putIfAbsent(b.name.toLowerCase(), () => []).add(b);
  }

  return OnboardingComplete(
    (b) => b
      ..profile = OnboardingProfile(
        (p) => p
          ..locale = locale == 'en'
              ? OnboardingProfileLocaleEnum.en
              : OnboardingProfileLocaleEnum.id
          ..baseCurrency = Currency.valueOf(draft.currency)
          ..incomeFrequency = switch (draft.frequency) {
            Frequency.daily => OnboardingProfileIncomeFrequencyEnum.DAILY,
            Frequency.weekly => OnboardingProfileIncomeFrequencyEnum.WEEKLY,
            Frequency.biweekly => OnboardingProfileIncomeFrequencyEnum.BIWEEKLY,
            Frequency.monthly => OnboardingProfileIncomeFrequencyEnum.MONTHLY,
          }
          ..incomeAnchor = _anchor(draft, now),
      ).toBuilder()
      ..accounts.addAll([
        for (final w in draft.wallets) ...[
          OnboardingAccount(
            (a) => a
              ..clientRef = w.id
              ..type = switch (w.type) {
                WalletType.bank => AccountType.BANK,
                WalletType.ewallet => AccountType.EWALLET,
                WalletType.cash => AccountType.CASH,
              }
              ..institutionCode = w.institutionCode
              ..institutionName = w.institutionName
              ..name = w.name
              ..cardDesign = w.design
              ..currency = Currency.valueOf(w.currency)
              ..isBudgeted = draft.isBudgeted(w)
              // The Pockets take over the money of a Wallet that has them.
              ..openingBalanceMinor = w.pockets.isEmpty ? w.balanceMinor : 0,
          ),
          for (final p in w.pockets)
            OnboardingAccount(
              (a) => a
                ..clientRef = p.id
                ..parentRef = w.id
                ..name = p.name
                ..openingBalanceMinor = p.amountMinor,
            ),
        ],
      ])
      ..envelopes.addAll([
        for (final group in byName.values) _envelope(group, period),
        for (final g in draft.activeGoals)
          OnboardingEnvelope(
            (e) => e
              ..clientRef = g.id
              ..name = g.name
              ..kind = EnvelopeKind.SAVINGS
              ..targetMinor = g.targetMinor
              ..targetDate = g.date?.toDate()
              ..targetParts.addAll([
                for (final p in g.parts)
                  GoalPart(
                    (b) => b
                      ..name = p.name
                      ..amountMinor = p.amountMinor,
                  ),
              ]),
          ),
      ])
      ..allocations.addAll([
        for (final group in byName.values)
          for (final entry in _perLeaf(group).entries)
            OnboardingAllocation(
              (a) => a
                ..accountRef = entry.key
                ..envelopeRef = group.first.id
                ..amountMinor = entry.value,
            ),
      ])
      // One item per Pocket line: the same bill on two Pockets is paid twice.
      ..recurringItems.addAll([
        for (final group in byName.values)
          for (final b in group)
            if (b.kind == BudgetKind.bill && b.dueDay != null)
              OnboardingRecurringItem(
                (r) => r
                  ..name = b.name
                  ..accountRef = b.leafId
                  ..envelopeRef = group.first.id
                  ..amountMinor = b.amountMinor
                  ..dueDay = b.dueDay,
              ),
      ]),
  );
}

OnboardingEnvelope _envelope(List<SetupBudget> group, BudgetPeriod period) {
  final first = group.first;
  // The wizard asks one amount per leaf and no separate limit or goal.
  final total = group.fold(0, (sum, b) => sum + b.amountMinor);
  return OnboardingEnvelope(
    (e) => e
      ..clientRef = first.id
      ..name = first.name
      ..icon = group.map((b) => b.icon).nonNulls.firstOrNull
      ..categoryCode = group.map((b) => b.category).nonNulls.firstOrNull
      ..kind = switch (first.kind) {
        BudgetKind.saving => EnvelopeKind.SAVINGS,
        BudgetKind.bill => EnvelopeKind.NEEDS,
        BudgetKind.limit =>
          group.any((b) => b.wants) ? EnvelopeKind.WANTS : EnvelopeKind.NEEDS,
      }
      ..budgetPeriod = first.kind == BudgetKind.limit ? period : null
      ..budgetLimitMinor = first.kind == BudgetKind.limit ? total : null
      ..targetMinor = first.kind == BudgetKind.saving ? total : null,
  );
}

/// What each leaf allocates; the same name twice on one leaf adds up.
Map<String, int> _perLeaf(List<SetupBudget> group) {
  final amounts = <String, int>{};
  for (final b in group) {
    amounts.update(
      b.leafId,
      (sum) => sum + b.amountMinor,
      ifAbsent: () => b.amountMinor,
    );
  }
  return amounts;
}

/// The next payday on or after [today]; none for a daily income.
Date? _anchor(SetupDraft draft, DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  switch (draft.frequency) {
    case Frequency.daily:
      return null;
    case Frequency.weekly:
      return day
          .add(Duration(days: (draft.weekday - day.weekday) % 7))
          .toDate();
    case Frequency.biweekly:
      // The income step needs the date before it lets the user go on.
      return (draft.biweeklyDate ?? day).toDate();
    case Frequency.monthly:
      DateTime inMonth(int offset) {
        final first = DateTime(day.year, day.month + offset);
        final last = DateTime(first.year, first.month + 1, 0).day;
        return DateTime(
          first.year,
          first.month,
          draft.monthDay < last ? draft.monthDay : last,
        );
      }

      final thisMonth = inMonth(0);
      return (thisMonth.isBefore(day) ? inMonth(1) : thisMonth).toDate();
  }
}

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => ApiOnboardingRepository(ref.watch(simpulApiProvider)),
);
