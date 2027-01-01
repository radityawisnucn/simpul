import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/presentation/session_controller.dart';
import 'package:simpul/features/home/presentation/home_screen.dart';
import 'package:simpul/features/setup/data/onboarding_repository.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul/features/setup/presentation/done_screen.dart';
import 'package:simpul/features/setup/presentation/keep_art.dart';
import 'package:simpul/features/setup/presentation/keep_screen.dart';
import 'package:simpul/features/setup/presentation/review_screen.dart';
import 'package:simpul/features/setup/presentation/setup_controller.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_onboarding_repository.dart';
import '../support/pump_app.dart';

late FakeOnboardingRepository _repo;
late ProviderContainer _container;

/// Signed out, filled in, at the last step (ADR-0034).
Future<void> _open(
  WidgetTester tester,
  FakeAuthRepository auth, {
  bool signedIn = false,
}) async {
  _repo = FakeOnboardingRepository();
  await pumpApp(
    tester,
    auth,
    overrides: [onboardingRepositoryProvider.overrideWithValue(_repo)],
  );
  _container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  _container
      .read(setupControllerProvider.notifier)
      .apply(
        (_) => const SetupDraft().saveWallet(
          const SetupWallet(
            id: 'w1',
            name: 'Gaji',
            institutionCode: 'bca',
            institutionName: 'BCA',
            type: WalletType.bank,
            currency: 'IDR',
            budgeted: true,
            balanceMinor: 2000000,
            design: 'bca-kk-visa-black',
          ),
        ),
      );
  await openPath(tester, '/setup/review');
  if (!signedIn) await _tap(tester, SemanticsIds.setupNextButton);
}

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

SetupDraft get _draft => _container.read(setupControllerProvider);

Future<void> _register(WidgetTester tester) async {
  await _tap(tester, SemanticsIds.setupKeepAccountItem);
  await enter(tester, SemanticsIds.registerNameInput, 'Raka');
  await enter(tester, SemanticsIds.registerEmailInput, 'raka@example.com');
  await enter(tester, SemanticsIds.registerPasswordInput, 'sandi-panjang-1');
  await _tap(tester, SemanticsIds.registerSubmitButton);
}

void main() {
  testWidgets('nothing is sent before the user says how to keep it', (
    tester,
  ) async {
    await _open(tester, FakeAuthRepository());
    expect(find.byType(KeepScreen), findsOneWidget);
    expect(find.textContaining('tersimpan 30 hari'), findsOneWidget);
    expect(_repo.calls, isEmpty);
  });

  testWidgets('a new account saves the draft and opens Home', (tester) async {
    await _open(
      tester,
      FakeAuthRepository(
        () => throw UnimplementedError(),
        () => throw UnimplementedError(),
        () async => fakeSession(isOnboarded: false),
      ),
    );
    await _register(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(_repo.calls, hasLength(1));
    expect(_repo.calls.single.draft.wallets.single.name, 'Gaji');
  });

  testWidgets('going on without an account saves it in a demo session', (
    tester,
  ) async {
    final auth = FakeAuthRepository(
      () async => fakeSession(isDemo: true, isOnboarded: false),
    );
    await _open(tester, auth);
    await _tap(tester, SemanticsIds.setupKeepAnonymousItem);

    expect(auth.demoCalls, 1);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(_repo.calls, hasLength(1));
  });

  testWidgets('an account that is already set up opens, the draft is unsent', (
    tester,
  ) async {
    await _open(
      tester,
      FakeAuthRepository(
        () => throw UnimplementedError(),
        () async => fakeSession(),
      ),
    );
    await _tap(tester, SemanticsIds.setupKeepLoginItem);
    await enter(tester, SemanticsIds.loginEmailInput, 'raka@example.com');
    await enter(tester, SemanticsIds.loginPasswordInput, 'sandi-panjang-1');
    await _tap(tester, SemanticsIds.loginSubmitButton);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(_repo.calls, isEmpty);
    expect(_draft.wallets, isEmpty);
  });

  testWidgets('a failed save keeps the draft and offers a retry', (
    tester,
  ) async {
    await _open(
      tester,
      FakeAuthRepository(
        () => throw UnimplementedError(),
        () => throw UnimplementedError(),
        () async => fakeSession(isOnboarded: false),
      ),
    );
    _repo.script = (n) async {
      if (n == 1) throw problemError(500, 'INTERNAL');
    };
    await _register(tester);
    expect(find.byType(ReviewScreen), findsOneWidget);
    expect(_draft.wallets, hasLength(1));

    await _tap(tester, SemanticsIds.setupReviewRetryButton);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('a demo that cannot start says so and keeps the draft', (
    tester,
  ) async {
    await _open(
      tester,
      FakeAuthRepository(() => throw problemError(429, 'RATE_LIMITED')),
    );
    await _tap(tester, SemanticsIds.setupKeepAnonymousItem);
    expect(byId(SemanticsIds.setupKeepErrorText), findsOneWidget);
    expect(_draft.wallets, hasLength(1));
  });

  testWidgets('signing out drops the draft', (tester) async {
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(isOnboarded: false),
    );
    _container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    _container
        .read(setupControllerProvider.notifier)
        .apply((d) => d.copyWith(monthDay: 3));
    await tester.pumpAndSettle();
    await _tap(tester, SemanticsIds.setupLogoutButton);
    expect(byId(SemanticsIds.welcomeStartButton), findsOneWidget);
    expect(_draft.monthDay, 25);
  });

  testWidgets('setup without a session never reaches the done screen', (
    tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository());
    await openPath(tester, '/setup/done');
    expect(byId(SemanticsIds.welcomeStartButton), findsOneWidget);
    // No Wallets yet: the last step leads back to them.
    ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(routerProvider).go('/setup/keep');
    await tester.pumpAndSettle();
    expect(find.text('Wallet yang kamu pakai'), findsOneWidget);
  });

  testWidgets('a reset password on the way still saves the draft', (
    tester,
  ) async {
    await _open(
      tester,
      FakeAuthRepository(
        () => throw UnimplementedError(),
        () async => fakeSession(isOnboarded: false),
      ),
    );
    await _tap(tester, SemanticsIds.setupKeepLoginItem);
    // Where the reset screen ends up.
    await openPath(tester, '/login?reset=done');
    await enter(tester, SemanticsIds.loginEmailInput, 'raka@example.com');
    await enter(tester, SemanticsIds.loginPasswordInput, 'sandi-panjang-1');
    await _tap(tester, SemanticsIds.loginSubmitButton);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(_repo.calls, hasLength(1));
  });

  testWidgets('a failed save is not sent again by coming back', (tester) async {
    await _open(
      tester,
      FakeAuthRepository(
        () => throw UnimplementedError(),
        () => throw UnimplementedError(),
        () async => fakeSession(isOnboarded: false),
      ),
    );
    _repo.script = (_) async => throw problemError(500, 'INTERNAL');
    await _register(tester);
    await openPath(tester, '/setup/wallets');
    await openPath(tester, '/setup/review');
    expect(_repo.calls, hasLength(1));
  });

  testWidgets('a session that expires in setup leaves the draft', (
    tester,
  ) async {
    final auth = FakeAuthRepository()
      ..restored = fakeSession(isOnboarded: false);
    await _open(tester, auth, signedIn: true);
    auth.restored = null;
    await _container.read(sessionControllerProvider.notifier).refreshAccess();
    await tester.pumpAndSettle();

    expect(find.byType(ReviewScreen), findsOneWidget);
    expect(_draft.wallets, hasLength(1));
    await _tap(tester, SemanticsIds.setupNextButton);
    expect(find.byType(KeepScreen), findsOneWidget);
  });

  testWidgets('more than a demo may hold is refused before it starts', (
    tester,
  ) async {
    final auth = FakeAuthRepository();
    await _open(tester, auth);
    _container
        .read(setupControllerProvider.notifier)
        .apply(
          (d) => d.copyWith(
            wallets: [
              for (var i = 0; i < 21; i++)
                SetupWallet(
                  id: 'x$i',
                  name: 'W$i',
                  institutionCode: 'bca',
                  institutionName: 'BCA',
                  type: WalletType.bank,
                  currency: 'IDR',
                  budgeted: true,
                  balanceMinor: 0,
                ),
            ],
          ),
        );
    await _tap(tester, SemanticsIds.setupKeepAnonymousItem);
    expect(byId(SemanticsIds.setupKeepErrorText), findsOneWidget);
    expect(auth.demoCalls, 0);
  });

  // Whoever was signed in here before owned the draft that comes after them.
  testWidgets('after a sign-out, going on without an account keeps the draft', (
    tester,
  ) async {
    final auth = FakeAuthRepository(
      () async => AuthSession(
        accessToken: 'd',
        user: fakeMe(
          isDemo: true,
          isOnboarded: false,
        ).rebuild((b) => b..id = 'another'),
      ),
    )..restored = fakeSession();
    _repo = FakeOnboardingRepository();
    await pumpApp(
      tester,
      auth,
      overrides: [onboardingRepositoryProvider.overrideWithValue(_repo)],
    );
    _container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    _container.read(setupControllerProvider);
    await _container.read(sessionControllerProvider.notifier).logout();
    await tester.pumpAndSettle();
    _container
        .read(setupControllerProvider.notifier)
        .apply((d) => d.saveWallet(_wallet('w1')));
    await openPath(tester, '/setup/keep');
    await _tap(tester, SemanticsIds.setupKeepAnonymousItem);

    expect(_repo.calls.single.draft.wallets, hasLength(1));
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('a Wallet added from the review leads back to it', (
    tester,
  ) async {
    await _open(tester, FakeAuthRepository(), signedIn: true);
    await _tap(tester, SemanticsIds.setupReviewAddWalletButton);
    expect(find.text('Wallet yang kamu pakai'), findsOneWidget);
    await _tap(tester, SemanticsIds.setupBackButton);
    expect(find.byType(ReviewScreen), findsOneWidget);

    await _tap(tester, SemanticsIds.setupReviewAddWalletButton);
    await _tap(tester, SemanticsIds.setupNextButton);
    expect(find.byType(ReviewScreen), findsOneWidget);
  });

  testWidgets('a new Space ends on the same page as the first', (tester) async {
    await _open(
      tester,
      FakeAuthRepository()
        ..restored = fakeSession(isOnboarded: false, spaceName: 'Usaha'),
      signedIn: true,
    );
    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    expect(find.byType(DoneScreen), findsOneWidget);
    expect(find.byType(KeepArt), findsOneWidget);
    expect(byId(SemanticsIds.setupKeepAccountItem), findsNothing);
    await _tap(tester, SemanticsIds.setupDoneHomeButton);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('without an account a new Space asks again, and takes it along', (
    tester,
  ) async {
    final auth =
        FakeAuthRepository(
            () => throw UnimplementedError(),
            () => throw UnimplementedError(),
            () async => fakeSession(displayName: 'Raka'),
          )
          ..restored = fakeSession(
            isDemo: true,
            isOnboarded: false,
            spaceName: 'Usaha',
          );
    await _open(tester, auth, signedIn: true);
    await _tap(tester, SemanticsIds.setupReviewSaveButton);
    expect(byId(SemanticsIds.accountGoogleButton), findsOneWidget);
    expect(byId(SemanticsIds.setupKeepAnonymousItem), findsOneWidget);
    await _register(tester);
    expect(auth.keptDemo, [true]);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Google without a client id says so', (tester) async {
    await _open(tester, FakeAuthRepository());
    await _tap(tester, SemanticsIds.accountGoogleButton);
    expect(
      textIn(
        SemanticsIds.accountErrorText,
        'Masuk dengan Google belum disiapkan di versi ini. Pakai email dulu.',
      ),
      findsOneWidget,
    );
  });
}

SetupWallet _wallet(String id) => SetupWallet(
  id: id,
  name: 'Gaji',
  institutionCode: 'bca',
  institutionName: 'BCA',
  type: WalletType.bank,
  currency: 'IDR',
  budgeted: true,
  balanceMinor: 2000000,
);
