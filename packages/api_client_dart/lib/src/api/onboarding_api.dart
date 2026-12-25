//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:simpul_api/src/model/catalog.dart';
import 'package:simpul_api/src/model/onboarding_complete.dart';
import 'package:simpul_api/src/model/onboarding_result.dart';
import 'package:simpul_api/src/model/problem.dart';

class OnboardingApi {

  final Dio _dio;

  final Serializers _serializers;

  const OnboardingApi(this._dio, this._serializers);

  /// Finish setup in one transaction
  /// Sets the profile, creates the Wallets, Pockets and Budgets, allocates Free Funds into Budgets and marks the user onboarded, all or nothing. &#x60;clientRef&#x60; names an item inside this request; &#x60;parentRef&#x60; names an earlier Wallet entry, and a Pocket entry sends only &#x60;name&#x60; and &#x60;openingBalanceMinor&#x60; (a Wallet with Pockets sends 0). Each allocation account must be a budgeted Pocket, or a budgeted Wallet without Pockets. &#x60;recurringItems&#x60; holds the Bills; &#x60;assets&#x60; must be empty until its ticket ships. Field errors name the item, e.g. &#x60;accounts[2].parentRef&#x60;. A second call after success is 409 ONBOARDING_ALREADY_COMPLETED. Open to a user who has not finished setup. 
  ///
  /// Parameters:
  /// * [onboardingComplete] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [idempotencyKey] - UUID the client chooses per submission and reuses when it retries it (ADR-0007). Required by every endpoint that creates a journal. Declared optional here because the server answers a missing key with 428 IDEMPOTENCY_KEY_REQUIRED and a malformed one with 400 (field Idempotency-Key). The same key with the same request replays the first response for 24 hours; the same key with another request is 422 IDEMPOTENCY_KEY_REUSED.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [OnboardingResult] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<OnboardingResult>> completeOnboarding({ 
    required OnboardingComplete onboardingComplete,
    String? xClient,
    String? idempotencyKey,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/onboarding/complete';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        if (xClient != null) r'X-Client': xClient,
        if (idempotencyKey != null) r'Idempotency-Key': idempotencyKey,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'bearerAuth',
          },
        ],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      const _type = FullType(OnboardingComplete);
      _bodyData = _serializers.serialize(onboardingComplete, specifiedType: _type);

    } catch(error, stackTrace) {
      throw DioException(
         requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    OnboardingResult? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(OnboardingResult),
      ) as OnboardingResult;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<OnboardingResult>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Institutions and currencies the setup wizard offers
  /// Open to a user who has not finished setup.
  ///
  /// Parameters:
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Catalog] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Catalog>> getOnboardingCatalog({ 
    String? xClient,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/onboarding/catalog';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        if (xClient != null) r'X-Client': xClient,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'bearerAuth',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    Catalog? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(Catalog),
      ) as Catalog;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Catalog>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Set a demo user up with sample data (FR-ONB-14)
  /// Does what the setup wizard does for a demo user who picked \&quot;Use sample data\&quot;: the profile (base currency IDR, a monthly income period that starts on the 1st of this month), five accounts (the Wallets Jago with two Pockets, BCA and GoPay), six Budgets (two of them savings targets), the money allocated to them, and then one income and four expenses of the current month. Everything goes through the ledger in one transaction and the user is marked onboarded, all or nothing. There is no body: the data is fixed by the server. Only a demo user may call it; any other user is 403 DEMO_ONLY. A second call after success is 409 ONBOARDING_ALREADY_COMPLETED. The answer is the one of &#x60;/onboarding/complete&#x60;. 
  ///
  /// Parameters:
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [idempotencyKey] - UUID the client chooses per submission and reuses when it retries it (ADR-0007). Required by every endpoint that creates a journal. Declared optional here because the server answers a missing key with 428 IDEMPOTENCY_KEY_REQUIRED and a malformed one with 400 (field Idempotency-Key). The same key with the same request replays the first response for 24 hours; the same key with another request is 422 IDEMPOTENCY_KEY_REUSED.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [OnboardingResult] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<OnboardingResult>> seedSampleData({ 
    String? xClient,
    String? idempotencyKey,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/onboarding/sample';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        if (xClient != null) r'X-Client': xClient,
        if (idempotencyKey != null) r'Idempotency-Key': idempotencyKey,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'bearerAuth',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    OnboardingResult? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(OnboardingResult),
      ) as OnboardingResult;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<OnboardingResult>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

}
