import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';

import 'support/fake_auth_repository.dart';
import 'support/pump_app.dart';

const _sentNotice = 'Jika email terdaftar, kode sudah dikirim ke email itu.';

Future<void> _openCodeStep(WidgetTester tester, FakeAuthRepository repo) async {
  await pumpApp(tester, repo);
  await tester.tap(byId(SemanticsIds.welcomeLoginButton));
  await tester.pumpAndSettle();
  await tester.tap(byId(SemanticsIds.loginForgotPasswordButton));
  await tester.pumpAndSettle();
  await enter(tester, SemanticsIds.forgotPasswordEmailInput, 'a@example.com');
  await tester.tap(byId(SemanticsIds.forgotPasswordSendButton));
  await tester.pumpAndSettle();
}

Future<void> _submitCode(WidgetTester tester) async {
  await enter(tester, SemanticsIds.forgotPasswordCodeInput, '012345');
  await enter(
    tester,
    SemanticsIds.forgotPasswordNewPasswordInput,
    'correct horse battery',
  );
  await tester.tap(byId(SemanticsIds.forgotPasswordResetButton));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('forgot flow moves to code step for any email', (tester) async {
    String? sent;
    final repo = FakeAuthRepository()..onRequestReset = (e) async => sent = e;
    await _openCodeStep(tester, repo);

    expect(sent, 'a@example.com');
    expect(find.text(_sentNotice), findsOneWidget);
    expect(byId(SemanticsIds.forgotPasswordCodeInput), findsOneWidget);
    expect(byId(SemanticsIds.forgotPasswordNewPasswordInput), findsOneWidget);
    expect(byId(SemanticsIds.forgotPasswordEmailInput), findsNothing);
  });

  testWidgets('forgot send requires an email', (tester) async {
    var calls = 0;
    final repo = FakeAuthRepository()..onRequestReset = (_) async => calls++;
    await pumpApp(tester, repo);
    await tester.tap(byId(SemanticsIds.welcomeLoginButton));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.loginForgotPasswordButton));
    await tester.pumpAndSettle();

    await tester.tap(byId(SemanticsIds.forgotPasswordSendButton));
    await tester.pumpAndSettle();

    expect(
      textIn(SemanticsIds.forgotPasswordEmailInput, 'Wajib diisi.'),
      findsOneWidget,
    );
    expect(calls, 0);
  });

  testWidgets('wrong code shows the generic error', (tester) async {
    final repo = FakeAuthRepository()
      ..onResetPassword = (_, _, _) async =>
          throw problemError(401, 'OTP_INVALID');
    await _openCodeStep(tester, repo);
    await _submitCode(tester);

    expect(
      textIn(
        SemanticsIds.forgotPasswordErrorText,
        'Kode salah atau kedaluwarsa.',
      ),
      findsOneWidget,
    );
    expect(byId(SemanticsIds.forgotPasswordCodeInput), findsOneWidget);
  });

  testWidgets('reset shows the new password rule under its field', (
    tester,
  ) async {
    final repo = FakeAuthRepository()
      ..onResetPassword = (_, _, _) async => throw problemError(
        400,
        'VALIDATION_FAILED',
        errors: [
          {'field': 'newPassword', 'code': 'TOO_COMMON'},
        ],
      );
    await _openCodeStep(tester, repo);
    await _submitCode(tester);

    expect(
      textIn(
        SemanticsIds.forgotPasswordNewPasswordInput,
        'Kata sandi ini terlalu umum. Pilih yang lain.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('code step counts down, then resends the code', (tester) async {
    final sent = <String>[];
    final repo = FakeAuthRepository()
      ..onRequestReset = (e) async => sent.add(e);
    await _openCodeStep(tester, repo);

    expect(find.text('Cek emailmu'), findsOneWidget);
    expect(find.text('Masukkan kode dan kata sandi baru.'), findsOneWidget);
    expect(find.text('Sandi baru'), findsOneWidget);
    expect(find.text('Kirim ulang dalam 1:00'), findsOneWidget);
    expect(byId(SemanticsIds.forgotPasswordResendButton), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Kirim ulang dalam 0:59'), findsOneWidget);

    await tester.pump(const Duration(seconds: 59));
    expect(find.textContaining('Kirim ulang dalam'), findsNothing);
    await tester.tap(byId(SemanticsIds.forgotPasswordResendButton));
    await tester.pumpAndSettle();

    expect(sent, ['a@example.com', 'a@example.com']);
    expect(find.text('Kirim ulang dalam 1:00'), findsOneWidget);
    expect(byId(SemanticsIds.forgotPasswordResendButton), findsNothing);
  });

  testWidgets('a failed resend can be retried at once', (tester) async {
    var calls = 0;
    final repo = FakeAuthRepository()
      ..onRequestReset = (_) async {
        if (++calls > 1) throw problemError(500, 'INTERNAL');
      };
    await _openCodeStep(tester, repo);
    await tester.pump(const Duration(seconds: 60));
    await tester.tap(byId(SemanticsIds.forgotPasswordResendButton));
    await tester.pumpAndSettle();

    expect(byId(SemanticsIds.forgotPasswordErrorText), findsOneWidget);
    expect(byId(SemanticsIds.forgotPasswordResendButton), findsOneWidget);
  });

  testWidgets('an empty code is reported under the boxes', (tester) async {
    await _openCodeStep(tester, FakeAuthRepository());
    await tester.tap(byId(SemanticsIds.forgotPasswordResetButton));
    await tester.pumpAndSettle();

    expect(
      textIn(SemanticsIds.forgotPasswordCodeInput, 'Wajib diisi.'),
      findsOneWidget,
    );

    await enter(tester, SemanticsIds.forgotPasswordCodeInput, '1');
    await tester.pump();

    expect(
      textIn(SemanticsIds.forgotPasswordCodeInput, 'Wajib diisi.'),
      findsNothing,
    );
  });

  testWidgets('reset success returns to login with the message', (
    tester,
  ) async {
    (String, String, String)? sent;
    final repo = FakeAuthRepository()
      ..onResetPassword = (e, c, p) async => sent = (e, c, p);
    await _openCodeStep(tester, repo);
    await _submitCode(tester);

    expect(sent, ('a@example.com', '012345', 'correct horse battery'));
    expect(byId(SemanticsIds.loginEmailInput), findsOneWidget);
    expect(find.text('Kata sandi diperbarui. Silakan masuk.'), findsOneWidget);
  });
}
