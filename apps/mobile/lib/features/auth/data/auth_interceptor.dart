import 'package:dio/dio.dart';

import '../../../core/api_error.dart';
import 'token_store.dart';

/// Adds the bearer token and, on an expired access token, refreshes once and retries once.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._token, this._refresh, this._dio);

  final AccessTokenHolder _token;
  final Future<bool> Function() _refresh;
  final Dio _dio;

  static const _retried = 'simpul_auth_retried';

  // Session endpoints answer 401 for bad credentials or a dead refresh token;
  // refreshing there would loop. /auth/me is a bearer call like any other.
  static const _sessionPaths = {
    '/auth/register',
    '/auth/login',
    '/auth/refresh',
    '/auth/logout',
    '/auth/demo',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _token.value;
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        problemCode(err) != 'UNAUTHENTICATED' ||
        _sessionPaths.contains(request.path) ||
        request.extra[_retried] == true) {
      return handler.next(err);
    }
    if (!await _refresh()) return handler.next(err);
    request.extra[_retried] = true;
    try {
      handler.resolve(await _dio.fetch<dynamic>(request));
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}
