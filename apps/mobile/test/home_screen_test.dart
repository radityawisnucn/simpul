import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/google_auth.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_google_auth.dart';
import 'support/pump_app.dart';

/// Password, logout and delete live on Settings, behind the avatar.
Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(byId(SemanticsIds.homeAvatarButton));
  await tester.pumpAndSettle();
  await tester.tap(byId(SemanticsIds.spaceSettingsButton));
  await tester.pumpAndSettle();
}

Future<void> _openPassword(WidgetTester tester) async {
  await _openSettings(tester);
  await tester.tap(byId(SemanticsIds.settingsPasswordButton));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home logout returns to welcome', (tester) async {
    final repo = FakeAuthRepository()
      ..restored = fakeSession(displayName: 'Rina');
    await pumpApp(tester, repo);
    expect(textIn(SemanticsIds.homeAvatarButton, 'Halo, Rina'), findsOneWidget);

    await _openSettings(tester);
    await tester.tap(byId(SemanticsIds.homeLogoutButton));
    await tester.pumpAndSettle();

    expect(repo.logoutCalls, 1);
    expect(byId(SemanticsIds.welcomeTryDemoButton), findsOneWidget);
  });

  testWidgets('a failed restore lands on welcome without logging out', (
    tester,
  ) async {
    final repo = FakeAuthRepository()..restoreError = Exception('offline');
    await pumpApp(tester, repo);

    expect(byId(SemanticsIds.welcomeTryDemoButton), findsOneWidget);
    expect(repo.logoutCalls, 0);
  });

  testWidgets('google-only user sees no current password field', (
    tester,
  ) async {
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(hasPassword: false),
    );
    await _openPassword(tester);
    expect(byId(SemanticsIds.homeNewPasswordInput), findsOneWidget);
    expect(byId(SemanticsIds.homeCurrentPasswordInput), findsNothing);
  });

  testWidgets('demo user sees no change password and no delete', (
    tester,
  ) async {
    await pumpApp(
      tester,
      FakeAuthRepository()
        ..restored = fakeSession(hasPassword: false, isDemo: true),
    );
    await _openSettings(tester);
    expect(byId(SemanticsIds.homeLogoutButton), findsOneWidget);
    expect(byId(SemanticsIds.settingsPasswordButton), findsNothing);
    expect(byId(SemanticsIds.homeNewPasswordInput), findsNothing);
    expect(byId(SemanticsIds.homeSetPasswordButton), findsNothing);
    expect(byId(SemanticsIds.homeCurrentPasswordInput), findsNothing);
    expect(byId(SemanticsIds.homeDeleteAccountButton), findsNothing);
  });

  testWidgets('change password sends currentPassword when the user has one', (
    tester,
  ) async {
    String? sent;
    final repo = FakeAuthRepository()
      ..restored = fakeSession()
      ..onSetPassword = (p) async => sent = p;
    await pumpApp(tester, repo);
    await _openPassword(tester);

    await enter(tester, SemanticsIds.homeNewPasswordInput, 'new horse battery');
    await tester.tap(byId(SemanticsIds.homeSetPasswordButton));
    await tester.pumpAndSettle();
    expect(
      textIn(SemanticsIds.homeCurrentPasswordInput, 'Wajib diisi.'),
      findsOneWidget,
    );
    expect(sent, isNull);

    await enter(
      tester,
      SemanticsIds.homeCurrentPasswordInput,
      'old horse battery',
    );
    await tester.tap(byId(SemanticsIds.homeSetPasswordButton));
    await tester.pumpAndSettle();

    expect(repo.sentCurrentPassword, 'old horse battery');
    expect(sent, 'new horse battery');
    expect(
      textIn(SemanticsIds.homePasswordSavedText, 'Kata sandi diperbarui.'),
      findsOneWidget,
    );
  });

  testWidgets('change password shows a wrong current password', (tester) async {
    final repo = FakeAuthRepository()
      ..restored = fakeSession()
      ..onSetPassword = (_) async =>
          throw problemError(401, 'INVALID_CREDENTIALS');
    await pumpApp(tester, repo);
    await _openPassword(tester);

    await enter(tester, SemanticsIds.homeCurrentPasswordInput, 'wrong one');
    await enter(tester, SemanticsIds.homeNewPasswordInput, 'new horse battery');
    await tester.tap(byId(SemanticsIds.homeSetPasswordButton));
    await tester.pumpAndSettle();

    expect(
      textIn(SemanticsIds.homeCurrentPasswordInput, 'Kata sandi salah.'),
      findsOneWidget,
    );
  });

  testWidgets('delete with password lands on welcome and clears tokens', (
    tester,
  ) async {
    String? sent;
    final repo = FakeAuthRepository()
      ..restored = fakeSession()
      ..onDeleteAccount = ({password, googleIdToken}) async => sent = password;
    await pumpApp(tester, repo);
    await _openSettings(tester);

    await tester.ensureVisible(byId(SemanticsIds.homeDeleteAccountButton));
    await tester.tap(byId(SemanticsIds.homeDeleteAccountButton));
    await tester.pumpAndSettle();
    expect(find.text('Hapus akun?'), findsOneWidget);
    await enter(tester, SemanticsIds.homeDeletePasswordInput, 'my password!');
    await tester.tap(byId(SemanticsIds.homeDeleteConfirmButton));
    await tester.pumpAndSettle();

    expect(sent, 'my password!');
    expect(repo.logoutCalls, 0);
    expect(find.text('Hapus akun?'), findsNothing);
    expect(byId(SemanticsIds.welcomeTryDemoButton), findsOneWidget);
  });

  testWidgets('delete on a rate limit says how long to wait', (tester) async {
    final repo = FakeAuthRepository()
      ..restored = fakeSession()
      ..onDeleteAccount = ({password, googleIdToken}) async =>
          throw problemError(429, 'RATE_LIMITED', retryAfter: '30');
    await pumpApp(tester, repo);
    await _openSettings(tester);

    await tester.ensureVisible(byId(SemanticsIds.homeDeleteAccountButton));
    await tester.tap(byId(SemanticsIds.homeDeleteAccountButton));
    await tester.pumpAndSettle();
    await enter(tester, SemanticsIds.homeDeletePasswordInput, 'my password!');
    await tester.tap(byId(SemanticsIds.homeDeleteConfirmButton));
    await tester.pumpAndSettle();

    expect(
      find.text('Terlalu banyak percobaan. Coba lagi dalam 30 detik.'),
      findsOneWidget,
    );
  });

  testWidgets('delete with a wrong password keeps the dialog open', (
    tester,
  ) async {
    final repo = FakeAuthRepository()
      ..restored = fakeSession()
      ..onDeleteAccount = ({password, googleIdToken}) async =>
          throw problemError(401, 'INVALID_CREDENTIALS');
    await pumpApp(tester, repo);
    await _openSettings(tester);

    await tester.ensureVisible(byId(SemanticsIds.homeDeleteAccountButton));
    await tester.tap(byId(SemanticsIds.homeDeleteAccountButton));
    await tester.pumpAndSettle();
    await enter(tester, SemanticsIds.homeDeletePasswordInput, 'wrong one');
    await tester.tap(byId(SemanticsIds.homeDeleteConfirmButton));
    await tester.pumpAndSettle();

    expect(
      textIn(SemanticsIds.homeDeletePasswordInput, 'Kata sandi salah.'),
      findsOneWidget,
    );
    await tester.tap(byId(SemanticsIds.homeDeleteCancelButton));
    await tester.pumpAndSettle();
    await tester.ensureVisible(byId(SemanticsIds.settingsBackButton));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.settingsBackButton));
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.homeAvatarButton), findsOneWidget);
  });

  testWidgets('google-only user deletes with a fresh Google token', (
    tester,
  ) async {
    String? sent;
    final repo = FakeAuthRepository()
      ..restored = fakeSession(hasPassword: false)
      ..onDeleteAccount = ({password, googleIdToken}) async =>
          sent = googleIdToken;
    await pumpApp(
      tester,
      repo,
      overrides: [
        googleAuthProvider.overrideWithValue(FakeGoogleAuth('fresh-token')),
        googleWebClientIdProvider.overrideWithValue('web-client-id'),
      ],
    );
    await _openSettings(tester);

    await tester.ensureVisible(byId(SemanticsIds.homeDeleteAccountButton));
    await tester.tap(byId(SemanticsIds.homeDeleteAccountButton));
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.homeDeletePasswordInput), findsNothing);
    await tester.tap(byId(SemanticsIds.homeDeleteConfirmButton));
    await tester.pumpAndSettle();

    expect(sent, 'fresh-token');
    expect(byId(SemanticsIds.welcomeTryDemoButton), findsOneWidget);
  });

  testWidgets('set password success shows passwordSaved', (tester) async {
    String? sent;
    final repo = FakeAuthRepository()
      ..restored = fakeSession(hasPassword: false)
      ..onSetPassword = (p) async => sent = p;
    await pumpApp(tester, repo);
    await _openPassword(tester);

    await enter(tester, SemanticsIds.homeNewPasswordInput, 'short');
    await tester.tap(byId(SemanticsIds.homeSetPasswordButton));
    await tester.pumpAndSettle();
    expect(
      textIn(
        SemanticsIds.homeNewPasswordInput,
        'Kata sandi minimal 10 karakter.',
      ),
      findsOneWidget,
    );
    expect(sent, isNull);

    await enter(
      tester,
      SemanticsIds.homeNewPasswordInput,
      'correct horse battery',
    );
    await tester.tap(byId(SemanticsIds.homeSetPasswordButton));
    await tester.pumpAndSettle();

    expect(sent, 'correct horse battery');
    expect(byId(SemanticsIds.homePasswordSavedText), findsOneWidget);
    expect(byId(SemanticsIds.homeNewPasswordInput), findsNothing);
  });

  testWidgets('set password shows the server field error', (tester) async {
    final repo = FakeAuthRepository()
      ..restored = fakeSession(hasPassword: false)
      ..onSetPassword = (_) async => throw problemError(
        400,
        'VALIDATION_FAILED',
        errors: [
          {'field': 'newPassword', 'code': 'TOO_COMMON'},
        ],
      );
    await pumpApp(tester, repo);
    await _openPassword(tester);

    await enter(tester, SemanticsIds.homeNewPasswordInput, 'password1234');
    await tester.tap(byId(SemanticsIds.homeSetPasswordButton));
    await tester.pumpAndSettle();

    expect(
      textIn(
        SemanticsIds.homeNewPasswordInput,
        'Kata sandi ini terlalu umum. Pilih yang lain.',
      ),
      findsOneWidget,
    );
  });
}
