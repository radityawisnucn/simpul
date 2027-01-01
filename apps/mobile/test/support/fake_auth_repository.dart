import 'dart:async';

import 'package:dio/dio.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul_api/simpul_api.dart';

import 'fake_api.dart';

Me fakeMe({
  String displayName = 'Demo',
  bool hasPassword = true,
  bool isDemo = false,
  bool isOnboarded = true,
  String locale = 'id',
}) => standardSerializers.deserializeWith(
  Me.serializer,
  meJson(
    displayName: displayName,
    hasPassword: hasPassword,
    isDemo: isDemo,
    isOnboarded: isOnboarded,
    locale: locale,
  ),
)!;

AuthSession fakeSession({
  String displayName = 'Demo',
  bool hasPassword = true,
  bool isDemo = false,
  bool isOnboarded = true,
  String locale = 'id',
  String? spaceName,
}) => AuthSession(
  accessToken: 'a',
  user: fakeMe(
    displayName: displayName,
    hasPassword: hasPassword,
    isDemo: isDemo,
    isOnboarded: isOnboarded,
    locale: locale,
  ).rebuild((b) => b..spaceName = spaceName),
);

/// A failed API call carrying a problem+json body.
DioException problemError(
  int status,
  String code, {
  List<Map<String, String>> errors = const [],
  String? retryAfter,
}) {
  final request = RequestOptions(path: '/auth');
  return DioException.badResponse(
    statusCode: status,
    requestOptions: request,
    response: Response(
      requestOptions: request,
      statusCode: status,
      data: {'status': status, 'code': code, 'errors': errors},
      headers: Headers.fromMap({
        'retry-after': ?(retryAfter == null ? null : [retryAfter]),
      }),
    ),
  );
}

Future<AuthSession> _unscripted() => throw UnimplementedError();

/// Signed out at start unless [restored] is given; calls are scripted.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository([
    this.demo = _unscripted,
    this.onLogin = _unscripted,
    this.onRegister = _unscripted,
  ]);

  final Future<AuthSession> Function() demo;
  final Future<AuthSession> Function() onLogin;
  final Future<AuthSession> Function() onRegister;
  Future<AuthSession> Function(String idToken) onGoogle = (_) => _unscripted();
  Future<void> Function(String newPassword) onSetPassword = (_) async {};
  Future<void> Function(String email) onRequestReset = (_) async {};
  Future<void> Function(String email, String code, String newPassword)
  onResetPassword = (_, _, _) async {};
  Future<void> Function({String? password, String? googleIdToken})
  onDeleteAccount = ({password, googleIdToken}) async {};
  String? sentCurrentPassword;
  AuthSession? restored;
  Object? restoreError;
  int demoCalls = 0;

  /// `keepDemo` of every way to an account that was taken.
  final keptDemo = <bool>[];
  int loginCalls = 0;
  int logoutCalls = 0;

  @override
  Future<AuthSession> startDemo() {
    demoCalls++;
    return demo();
  }

  @override
  Future<AuthSession?> restore() async {
    if (restoreError case final e?) throw e;
    return restored;
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    restored = null;
  }

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
    bool keepDemo = false,
  }) {
    loginCalls++;
    keptDemo.add(keepDemo);
    return onLogin();
  }

  @override
  Future<AuthSession> register({
    required String email,
    required String password,
    required String displayName,
    bool keepDemo = false,
  }) {
    keptDemo.add(keepDemo);
    return onRegister();
  }

  @override
  Future<AuthSession> signInWithGoogle(
    String idToken, {
    bool keepDemo = false,
  }) {
    keptDemo.add(keepDemo);
    return onGoogle(idToken);
  }

  @override
  Future<void> setPassword({String? current, required String newPassword}) {
    sentCurrentPassword = current;
    return onSetPassword(newPassword);
  }

  @override
  Future<void> requestReset(String email) => onRequestReset(email);

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => onResetPassword(email, code, newPassword);

  @override
  Future<void> deleteAccount({String? password, String? googleIdToken}) async {
    await onDeleteAccount(password: password, googleIdToken: googleIdToken);
    restored = null;
  }

  List<Space> spaceList = const [];
  Object? spacesError;
  Future<AuthSession> Function(String id) onSwitch = (_) => _unscripted();
  final createdSpaces = <String>[];

  /// Holds a new Space back, as a slow network would.
  Completer<void>? createGate;

  @override
  Future<List<Space>> spaces() async {
    if (spacesError case final e?) throw e;
    return spaceList;
  }

  @override
  Future<Space> createSpace(String name) async {
    createdSpaces.add(name);
    await createGate?.future;
    final made = Space(
      (b) => b
        ..id = 'space-$name'
        ..name = name
        ..isOnboarded = false
        ..isSample = false,
    );
    spaceList = [...spaceList, made];
    return made;
  }

  final sampleKeys = <String>[];
  Object? sampleError;
  final deletedSpaces = <String>[];

  @override
  Future<Space> createSampleSpace({required String idempotencyKey}) async {
    sampleKeys.add(idempotencyKey);
    if (sampleError case final e?) throw e;
    final made = Space(
      (b) => b
        ..id = 'sample'
        ..name = 'Contoh'
        ..isOnboarded = true
        ..isSample = true,
    );
    spaceList = [...spaceList, made];
    return made;
  }

  @override
  Future<void> deleteSpace(String id) async {
    deletedSpaces.add(id);
    spaceList = [
      for (final s in spaceList)
        if (s.id != id) s,
    ];
  }

  @override
  Future<AuthSession> switchSpace(String id) => onSwitch(id);
}
