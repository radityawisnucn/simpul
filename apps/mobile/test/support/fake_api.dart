import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:simpul/features/auth/data/token_store.dart';

typedef Reply = Future<FakeReply> Function(RequestOptions request);

class FakeReply {
  FakeReply(this.status, [this.body, this.headers = const {}]);

  final int status;
  final Object? body;

  /// Extra response headers by lower-case name.
  final Map<String, List<String>> headers;

  static FakeReply problem(int status, String code) =>
      FakeReply(status, {'status': status, 'code': code, 'title': code});
}

/// Answers dio requests from [reply] and records every request it saw.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.reply);

  Reply reply;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    // Snapshot: a retry mutates the same RequestOptions.
    requests.add(options.copyWith(headers: Map.of(options.headers)));
    final r = await reply(options);
    final contentType = r.status >= 400
        ? 'application/problem+json'
        : 'application/json';
    return ResponseBody.fromString(
      r.body == null ? '' : jsonEncode(r.body),
      r.status,
      headers: {
        Headers.contentTypeHeader: [contentType],
        ...r.headers,
      },
    );
  }

  @override
  void close({bool force = false}) {}

  List<RequestOptions> to(String path) =>
      requests.where((r) => r.path == path).toList();
}

class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = null;
}

Map<String, Object?> meJson({
  String displayName = 'Demo',
  bool hasPassword = true,
  bool isDemo = false,
  bool isOnboarded = true,
  String locale = 'id',
}) => {
  'id': '00000000-0000-0000-0000-000000000001',
  'displayName': displayName,
  'email': 'a@example.com',
  'role': 'USER',
  'locale': locale,
  'baseCurrency': 'IDR',
  'timezone': 'Asia/Jakarta',
  'ratio': {'needs': 50, 'wants': 30, 'savings': 20},
  'isOnboarded': isOnboarded,
  'isDemo': isDemo,
  'hasPassword': hasPassword,
  'hasGoogle': false,
};

Map<String, Object?> sessionJson(String access, {String? refresh}) => {
  'accessToken': access,
  'accessTokenExpiresAt': '2026-12-04T10:00:00Z',
  'refreshToken': ?refresh,
  'user': meJson(),
};
