import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/knot_loader.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/home/presentation/home_screen.dart';
import 'package:simpul/features/setup/data/onboarding_repository.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';
import 'package:simpul/features/setup/presentation/done_screen.dart';
import 'package:simpul/features/setup/presentation/review_screen.dart';
import 'package:simpul/features/setup/presentation/setup_controller.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_onboarding_repository.dart';
import '../support/pump_app.dart';

SetupDraft _draft() => const SetupDraft().saveWallet(
  const SetupWallet(
    id: 'w1',
    name: 'Gaji',
    institutionCode: 'bca',
    institutionName: 'BCA',
    type: WalletType.bank,
    currency: 'IDR',
    budgeted: true,
    balanceMinor: 2000000,
  ),
);

late FakeOnboardingRepository _repo;
late ProviderContainer _container;

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('id'),
}) async {
  _repo = FakeOnboardingRepository();
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(isOnboarded: false),
    locale: locale,
    overrides: [onboardingRepositoryProvider.overrideWithValue(_repo)],
  );
  _container = ProviderScope.containerOf(
    tester.element(byId(SemanticsIds.setupNextButton)),
  );
  _container.read(setupControllerProvider.notifier).apply((_) => _draft());
  _container.read(routerProvider).go('/setup/review');
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pump();
}

void main() {
  testWidgets('sends once while pending and ends on the done screen', (
    tester,
  ) async {
    await _open(tester);
    final pending = Completer<void>();
    _repo.script = (_) => pending.future;

    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    expect(find.text('Menyimpan...'), findsOneWidget);
    expect(
      find.descendant(
        of: byId(SemanticsIds.setupReviewSaveButton),
        matching: find.byType(KnotLoader),
      ),
      findsOneWidget,
    );
    await tester.tap(byId(SemanticsIds.setupReviewSaveButton));
    await tester.pump();
    expect(_repo.calls, hasLength(1));
    expect(find.byType(DoneScreen), findsNothing);

    pending.complete();
    await tester.pumpAndSettle();
    expect(find.byType(DoneScreen), findsOneWidget);
    expect(_repo.calls.single.locale, 'id');
  });

  testWidgets('sends the active language', (tester) async {
    await _open(tester, locale: const Locale('en'));
    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    await tester.pumpAndSettle();
    expect(_repo.calls.single.locale, 'en');
  });

  testWidgets('a failure keeps the screen and a retry reuses the key', (
    tester,
  ) async {
    await _open(tester);
    _repo.script = (n) async {
      if (n == 1) throw problemError(409, 'LIMIT_REACHED');
    };

    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    await tester.pumpAndSettle();
    expect(find.byType(ReviewScreen), findsOneWidget);
    expect(find.textContaining('terlalu banyak'), findsOneWidget);
    // Only an edit fixes it: the button keeps its label.
    expect(byId(SemanticsIds.setupReviewRetryButton), findsNothing);
    expect(find.text('Simpan dan mulai'), findsOneWidget);

    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    await tester.pumpAndSettle();
    expect(_repo.calls, hasLength(2));
    expect(_repo.calls[1].key, _repo.calls[0].key);
    expect(find.byType(DoneScreen), findsOneWidget);
  });

  testWidgets('a taken name asks for an edit, not a retry', (tester) async {
    await _open(tester);
    _repo.script = (n) async {
      if (n == 1) throw problemError(409, 'NAME_TAKEN');
    };

    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    await tester.pumpAndSettle();
    expect(find.byType(ReviewScreen), findsOneWidget);
    expect(find.textContaining('Ganti salah satu nama'), findsOneWidget);
    expect(byId(SemanticsIds.setupReviewRetryButton), findsNothing);
    expect(find.text('Simpan dan mulai'), findsOneWidget);
  });

  testWidgets('a retry sends the body of the first attempt', (tester) async {
    await _open(tester);
    final controller = _container.read(setupControllerProvider.notifier);
    final first = controller.attempt('id');
    // A language switch between the timeout and the retry: same key, so the
    // same body, or the server answers 422 IDEMPOTENCY_KEY_REUSED.
    expect(controller.attempt('en'), first);

    controller.apply((d) => d);
    final next = controller.attempt('en');
    expect(next.locale, 'en');
    expect(next.key, isNot(first.key));
  });

  testWidgets('a changed draft gets a new key', (tester) async {
    await _open(tester);
    _repo.script = (n) async {
      if (n == 1) throw problemError(409, 'INSUFFICIENT_FUNDS');
    };
    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    await tester.pumpAndSettle();
    expect(find.textContaining('Dana Bebas'), findsWidgets);
    expect(find.text('Simpan dan mulai'), findsOneWidget);

    _container
        .read(setupControllerProvider.notifier)
        .apply(
          (d) => d.saveBudget(
            const SetupBudget(
              id: 'b1',
              leafId: 'w1',
              name: 'Makan',
              kind: BudgetKind.limit,
              amountMinor: 500000,
            ),
          ),
        );
    await tester.pumpAndSettle();

    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    await tester.pumpAndSettle();
    expect(_repo.calls[1].key, isNot(_repo.calls[0].key));
  });

  testWidgets('the message follows the problem code', (tester) async {
    await _open(tester);
    final failures = <Object>[
      problemError(400, 'VALIDATION_FAILED'),
      DioException(requestOptions: RequestOptions(path: '/x')),
    ];
    _repo.script = (n) async => throw failures[n - 1];

    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    await tester.pumpAndSettle();
    expect(find.textContaining('tidak valid'), findsOneWidget);

    await _tap(tester, SemanticsIds.setupReviewRetryButton);
    await tester.pumpAndSettle();
    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsOneWidget);
    expect(find.byType(ReviewScreen), findsOneWidget);
  });

  testWidgets('a rate limit says how long to wait', (tester) async {
    await _open(tester);
    _repo.script = (_) async =>
        throw problemError(429, 'RATE_LIMITED', retryAfter: '30');

    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    await tester.pumpAndSettle();
    expect(
      find.text('Terlalu banyak percobaan. Coba lagi dalam 30 detik.'),
      findsOneWidget,
    );
  });

  testWidgets('an unexpected error ends the spinner and allows a retry', (
    tester,
  ) async {
    await _open(tester);
    _repo.script = (n) async {
      if (n == 1) throw StateError('bad draft');
    };

    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    await tester.pumpAndSettle();
    expect(find.byType(KnotLoader), findsNothing);
    expect(find.text('Menyimpan...'), findsNothing);
    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsOneWidget);

    await _tap(tester, SemanticsIds.setupReviewRetryButton);
    await tester.pumpAndSettle();
    expect(_repo.calls, hasLength(2));
    expect(find.byType(DoneScreen), findsOneWidget);
  });

  testWidgets('a retry sends the same key and the same request time', (
    tester,
  ) async {
    await _open(tester);
    _repo.script = (n) async {
      if (n == 1) throw StateError('timeout');
    };
    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    await tester.pumpAndSettle();
    await _tap(tester, SemanticsIds.setupReviewRetryButton);
    await tester.pumpAndSettle();

    expect(_repo.calls[0].now, isNotNull);
    expect(_repo.calls[1].now, _repo.calls[0].now);
  });

  testWidgets('leaving while a request is in flight keeps the key', (
    tester,
  ) async {
    await _open(tester);
    final pending = Completer<void>();
    _repo.script = (n) => n == 1 ? pending.future : Future.value();

    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    _container.read(routerProvider).go('/setup/wallets');
    await tester.pumpAndSettle();
    _container.read(routerProvider).go('/setup/review');
    await tester.pumpAndSettle();

    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    await tester.pumpAndSettle();
    expect(_repo.calls, hasLength(2));
    expect(_repo.calls[1].key, _repo.calls[0].key);
    expect(_repo.calls[1].now, _repo.calls[0].now);
    pending.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('ONBOARDING_ALREADY_COMPLETED counts as done', (tester) async {
    await _open(tester);
    _repo.script = (_) async =>
        throw problemError(409, 'ONBOARDING_ALREADY_COMPLETED');
    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    await tester.pumpAndSettle();
    expect(find.byType(DoneScreen), findsOneWidget);
  });

  testWidgets('Masuk ke Home after a save lands on Home', (tester) async {
    await _open(tester);
    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    await tester.pumpAndSettle();
    expect(find.byType(DoneScreen), findsOneWidget);

    await _tap(tester, SemanticsIds.setupDoneHomeButton);
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
