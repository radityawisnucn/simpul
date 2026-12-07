import 'dart:async';

import 'package:simpul/features/auth/data/google_auth.dart';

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
