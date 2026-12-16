import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/setup/data/onboarding_repository.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';
import 'package:simpul_api/simpul_api.dart';

import '../support/fake_api.dart';

SetupBudget _budget(
  String id,
  String leaf,
  String name,
  BudgetKind kind,
  int amount, {
  int? dueDay,
}) => SetupBudget(
  id: id,
  leafId: leaf,
  name: name,
  kind: kind,
  amountMinor: amount,
  dueDay: dueDay,
);

final _draft = SetupDraft(
  wallets: const [
    SetupWallet(
      id: 'w1',
      name: 'Utama',
      institutionCode: 'jago',
      institutionName: 'Jago',
      type: WalletType.bank,
      currency: 'IDR',
      budgeted: true,
      balanceMinor: 3250000,
      pockets: [
        SetupPocket(id: 'p1', name: 'Harian', amountMinor: 1250000),
        SetupPocket(id: 'p2', name: 'Tabungan', amountMinor: 2000000),
      ],
    ),
    SetupWallet(
      id: 'w2',
      name: 'Dompet',
      institutionCode: 'cash',
      institutionName: 'Tunai',
      type: WalletType.cash,
      currency: 'IDR',
      budgeted: true,
      balanceMinor: 100000,
    ),
    SetupWallet(
      id: 'w3',
      name: 'Dolar',
      institutionCode: 'wise',
      institutionName: 'Wise',
      type: WalletType.ewallet,
      currency: 'USD',
      budgeted: true,
      balanceMinor: 5000,
    ),
  ],
  budgets: [
    _budget('b1', 'p1', 'Makan', BudgetKind.limit, 500000),
    _budget('b2', 'p2', 'makan', BudgetKind.limit, 300000),
    _budget('b3', 'p1', 'Internet', BudgetKind.bill, 395000, dueDay: 5),
    _budget('b4', 'p2', 'Dana Darurat', BudgetKind.saving, 600000),
    _budget('b5', 'w3', 'Ignored', BudgetKind.limit, 1000),
  ],
);

final _now = DateTime(2026, 12, 15);

Object? _json(OnboardingComplete r) =>
    standardSerializers.serializeWith(OnboardingComplete.serializer, r);

void main() {
  test('the draft becomes one request, same-named Budgets merged', () {
    final request = buildCompleteRequest(
      _draft,
      locale: 'id',
      now: DateTime(2026, 12, 15),
    );

    expect(_json(request), {
      'profile': {
        'locale': 'id',
        'baseCurrency': 'IDR',
        'incomeFrequency': 'MONTHLY',
        'incomeAnchor': '2026-12-25',
      },
      'accounts': [
        {
          'clientRef': 'w1',
          'type': 'BANK',
          'institutionCode': 'jago',
          'institutionName': 'Jago',
          'name': 'Utama',
          'currency': 'IDR',
          'isBudgeted': true,
          'openingBalanceMinor': 0,
        },
        {
          'clientRef': 'p1',
          'parentRef': 'w1',
          'name': 'Harian',
          'openingBalanceMinor': 1250000,
        },
        {
          'clientRef': 'p2',
          'parentRef': 'w1',
          'name': 'Tabungan',
          'openingBalanceMinor': 2000000,
        },
        {
          'clientRef': 'w2',
          'type': 'CASH',
          'institutionCode': 'cash',
          'institutionName': 'Tunai',
          'name': 'Dompet',
          'currency': 'IDR',
          'isBudgeted': true,
          'openingBalanceMinor': 100000,
        },
        {
          'clientRef': 'w3',
          'type': 'EWALLET',
          'institutionCode': 'wise',
          'institutionName': 'Wise',
          'name': 'Dolar',
          'currency': 'USD',
          'isBudgeted': false,
          'openingBalanceMinor': 5000,
        },
      ],
      'envelopes': [
        {
          'clientRef': 'b1',
          'name': 'Makan',
          'kind': 'NEEDS',
          'budgetPeriod': 'MONTHLY',
          'budgetLimitMinor': 800000,
        },
        {'clientRef': 'b3', 'name': 'Internet', 'kind': 'NEEDS'},
        {
          'clientRef': 'b4',
          'name': 'Dana Darurat',
          'kind': 'SAVINGS',
          'targetMinor': 600000,
        },
      ],
      'allocations': [
        {'accountRef': 'p1', 'envelopeRef': 'b1', 'amountMinor': 500000},
        {'accountRef': 'p2', 'envelopeRef': 'b1', 'amountMinor': 300000},
        {'accountRef': 'p1', 'envelopeRef': 'b3', 'amountMinor': 395000},
        {'accountRef': 'p2', 'envelopeRef': 'b4', 'amountMinor': 600000},
      ],
      'recurringItems': <Object?>[],
    });
  });

  test('the period follows the income frequency, Fun is a want', () {
    SetupDraft draft(Frequency f, {DateTime? date}) => SetupDraft(
      frequency: f,
      weekday: DateTime.friday,
      biweeklyDate: date,
      wallets: const [
        SetupWallet(
          id: 'w1',
          name: 'A',
          institutionCode: 'jago',
          institutionName: 'Jago',
          type: WalletType.bank,
          currency: 'IDR',
          budgeted: true,
          balanceMinor: 100000,
        ),
      ],
      budgets: [
        SetupBudget(
          id: 'b1',
          leafId: 'w1',
          name: 'Streaming',
          kind: BudgetKind.limit,
          amountMinor: 5000,
          wants: true,
        ),
      ],
    );
    final now = DateTime(2026, 12, 15); // a Tuesday

    Map<String, Object?> profile(OnboardingComplete r) =>
        ((_json(r) as Map)['profile'] as Map).cast();
    Map<String, Object?> envelope(OnboardingComplete r) =>
        (((_json(r) as Map)['envelopes'] as List).single as Map).cast();

    final daily = buildCompleteRequest(
      draft(Frequency.daily),
      locale: 'en',
      now: now,
    );
    expect(profile(daily).containsKey('incomeAnchor'), isFalse);
    expect(envelope(daily)['budgetPeriod'], 'DAILY');
    expect(envelope(daily)['kind'], 'WANTS');

    final weekly = buildCompleteRequest(
      draft(Frequency.weekly),
      locale: 'en',
      now: now,
    );
    expect(profile(weekly)['locale'], 'en');
    expect(profile(weekly)['incomeAnchor'], '2026-12-18');
    expect(envelope(weekly)['budgetPeriod'], 'WEEKLY');

    final biweekly = buildCompleteRequest(
      draft(Frequency.biweekly, date: DateTime(2026, 12, 30)),
      locale: 'en',
      now: now,
    );
    expect(profile(biweekly)['incomeAnchor'], '2026-12-30');
    expect(envelope(biweekly)['budgetPeriod'], 'WEEKLY');
  });

  test('only a Budget flagged as wants is WANTS, whatever its name', () {
    SetupDraft draft(List<SetupBudget> budgets) => SetupDraft(
      wallets: const [
        SetupWallet(
          id: 'w1',
          name: 'A',
          institutionCode: 'jago',
          institutionName: 'Jago',
          type: WalletType.bank,
          currency: 'IDR',
          budgeted: true,
          balanceMinor: 100000,
        ),
      ],
      budgets: budgets,
    );
    String kind(SetupDraft d) =>
        (((_json(buildCompleteRequest(d, locale: 'id', now: _now))
                            as Map)['envelopes']
                        as List)
                    .single
                as Map)['kind']
            as String;

    expect(
      kind(draft([_budget('b1', 'w1', 'Hiburan', BudgetKind.limit, 5000)])),
      'NEEDS',
    );
  });

  test('the language code picks id or en and never throws', () {
    String locale(String code) =>
        ((_json(
                      buildCompleteRequest(
                        const SetupDraft(),
                        locale: code,
                        now: _now,
                      ),
                    )
                    as Map)['profile']
                as Map)['locale']
            as String;

    expect(locale('en'), 'en');
    expect(locale('id'), 'id');
    expect(locale('de'), 'id');
  });

  test('the next month day rolls over and stays inside short months', () {
    OnboardingComplete at(int monthDay, DateTime now) => buildCompleteRequest(
      SetupDraft(monthDay: monthDay),
      locale: 'id',
      now: now,
    );
    String? anchor(OnboardingComplete r) =>
        ((_json(r) as Map)['profile'] as Map)['incomeAnchor'] as String?;

    expect(anchor(at(25, DateTime(2026, 12, 25))), '2026-12-25');
    expect(anchor(at(10, DateTime(2026, 12, 15))), '2027-01-10');
    expect(anchor(at(31, DateTime(2027, 2, 3))), '2027-02-28');
  });

  test('complete posts the request with the key', () async {
    final api = SimpulApi(
      basePathOverride: 'http://api.test',
      interceptors: [],
    );
    final adapter = FakeAdapter(
      (_) async => FakeReply(201, {
        'isOnboarded': true,
        'accounts': <Object?>[],
        'envelopes': <Object?>[],
      }),
    );
    api.dio.httpClientAdapter = adapter;

    await ApiOnboardingRepository(api).complete(
      _draft,
      locale: 'id',
      idempotencyKey: '11111111-1111-4111-8111-111111111111',
      now: _now,
    );

    final sent = adapter.requests.single;
    expect(sent.path, '/onboarding/complete');
    expect(
      sent.headers['Idempotency-Key'],
      '11111111-1111-4111-8111-111111111111',
    );
    expect((sent.data as Map)['allocations'], hasLength(4));
  });

  test('the same key and time send the same body on a later day', () async {
    final api = SimpulApi(
      basePathOverride: 'http://api.test',
      interceptors: [],
    );
    final adapter = FakeAdapter(
      (_) async => FakeReply(201, {
        'isOnboarded': true,
        'accounts': <Object?>[],
        'envelopes': <Object?>[],
      }),
    );
    api.dio.httpClientAdapter = adapter;
    final repo = ApiOnboardingRepository(api);
    const key = '11111111-1111-4111-8111-111111111111';

    await repo.complete(
      _draft,
      locale: 'id',
      idempotencyKey: key,
      now: DateTime(2026, 12, 15, 23, 59),
    );
    await repo.complete(
      _draft,
      locale: 'id',
      idempotencyKey: key,
      now: DateTime(2026, 12, 15, 23, 59),
    );
    await repo.complete(
      _draft,
      locale: 'id',
      idempotencyKey: key,
      now: DateTime(2027, 3, 1),
    );

    expect(adapter.requests[1].data, adapter.requests[0].data);
    expect(adapter.requests[2].data, isNot(adapter.requests[0].data));
  });

  test('a conflict surfaces as a DioException', () async {
    final api = SimpulApi(
      basePathOverride: 'http://api.test',
      interceptors: [],
    );
    api.dio.httpClientAdapter = FakeAdapter(
      (_) async => FakeReply.problem(409, 'ONBOARDING_ALREADY_COMPLETED'),
    );

    await expectLater(
      ApiOnboardingRepository(api).complete(
        _draft,
        locale: 'id',
        idempotencyKey: '11111111-1111-4111-8111-111111111111',
        now: _now,
      ),
      throwsA(isA<DioException>()),
    );
  });
}
