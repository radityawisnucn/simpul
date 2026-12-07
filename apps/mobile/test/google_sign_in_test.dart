import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/google_auth.dart';

import 'support/fake_auth_repository.dart';
import 'support/pump_app.dart';

/// Stands in for the Google plugin: [authenticate] emits [token].
class FakeGoogleAuth implements GoogleAuth {
  FakeGoogleAuth([this.token = 'google-id-token']);

  final String token;
  final _tokens = StreamController<String>.broadcast();
  int initCalls = 0;

  @override
  Future<void> init() async => initCalls++;

  @override
  Stream<String> get idTokens => _tokens.stream;

  @override
  bool get canAuthenticate => true;

  @override
  Future<void> authenticate() async => _tokens.add(token);

  void emitError(Object e) => _tokens.addError(e);
}

void main() {
  testWidgets('a Google id token signs in and lands on home', (tester) async {
    String? sent;
    final repo = FakeAuthRepository()
      ..onGoogle = (idToken) async {
        sent = idToken;
        return fakeSession(displayName: 'Rina');
      };
    await pumpApp(
      tester,
      repo,
      overrides: [
        googleAuthProvider.overrideWithValue(FakeGoogleAuth()),
        googleWebClientIdProvider.overrideWithValue('web-client-id'),
      ],
    );
    await tester.tap(byId(SemanticsIds.welcomeLoginButton));
    await tester.pumpAndSettle();

    await tester.tap(byId(SemanticsIds.loginGoogleButton));
    await tester.pumpAndSettle();

    expect(sent, 'google-id-token');
    expect(textIn(SemanticsIds.homeGreetingText, 'Halo, Rina'), findsOneWidget);
  });

  testWidgets('google button hidden without client id', (tester) async {
    final google = FakeGoogleAuth();
    await pumpApp(
      tester,
      FakeAuthRepository(),
      overrides: [googleAuthProvider.overrideWithValue(google)],
    );
    await tester.tap(byId(SemanticsIds.welcomeLoginButton));
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.loginGoogleButton), findsNothing);

    await tester.tap(byId(SemanticsIds.loginToRegisterButton));
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.registerGoogleButton), findsNothing);
    expect(google.initCalls, 0);
  });

  testWidgets('register shows the google button with a client id', (
    tester,
  ) async {
    await pumpApp(
      tester,
      FakeAuthRepository(),
      overrides: [
        googleAuthProvider.overrideWithValue(FakeGoogleAuth()),
        googleWebClientIdProvider.overrideWithValue('web-client-id'),
      ],
    );
    await tester.tap(byId(SemanticsIds.welcomeRegisterButton));
    await tester.pumpAndSettle();

    expect(byId(SemanticsIds.registerGoogleButton), findsOneWidget);
  });

  const failedText = 'Gagal masuk dengan Google. Coba lagi.';

  Future<void> openLogin(
    WidgetTester tester,
    FakeAuthRepository repo,
    FakeGoogleAuth google,
  ) async {
    await pumpApp(
      tester,
      repo,
      overrides: [
        googleAuthProvider.overrideWithValue(google),
        googleWebClientIdProvider.overrideWithValue('web-client-id'),
      ],
    );
    await tester.tap(byId(SemanticsIds.welcomeLoginButton));
    await tester.pumpAndSettle();
  }

  testWidgets('a failed Google sign-in shows the message and can retry', (
    tester,
  ) async {
    var calls = 0;
    final repo = FakeAuthRepository()
      ..onGoogle = (_) async {
        if (calls++ == 0) throw Exception('network');
        return fakeSession(displayName: 'Rina');
      };
    await openLogin(tester, repo, FakeGoogleAuth());

    await tester.tap(byId(SemanticsIds.loginGoogleButton));
    await tester.pumpAndSettle();

    expect(find.text(failedText), findsOneWidget);
    expect(byId(SemanticsIds.loginGoogleButton), findsOneWidget);

    await tester.tap(byId(SemanticsIds.loginGoogleButton));
    await tester.pumpAndSettle();

    expect(calls, 2);
    expect(textIn(SemanticsIds.homeGreetingText, 'Halo, Rina'), findsOneWidget);
  });

  testWidgets('an error on the token stream shows the message', (tester) async {
    final google = FakeGoogleAuth();
    await openLogin(tester, FakeAuthRepository(), google);
    expect(find.text(failedText), findsNothing);

    google.emitError(Exception('plugin failure'));
    await tester.pumpAndSettle();

    expect(find.text(failedText), findsOneWidget);
    expect(byId(SemanticsIds.loginGoogleButton), findsOneWidget);
  });
}
