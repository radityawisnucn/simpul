//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:simpul_api/src/api_util.dart';
import 'package:simpul_api/src/model/allocation_create.dart';
import 'package:simpul_api/src/model/allocation_shortfalls.dart';
import 'package:simpul_api/src/model/journal_detail.dart';
import 'package:simpul_api/src/model/last_allocation.dart';
import 'package:simpul_api/src/model/problem.dart';

class AllocationsApi {

  final Dio _dio;

  final Serializers _serializers;

  const AllocationsApi(this._dio, this._serializers);

  /// Allocate Free Funds of one account to Budgets
  /// Moves money from the Free Funds cell of one budgeted account into 1 to 30 Budget cells of the same account in one ALLOCATION journal (BR-04, FR-TRF-06); the account balance does not change. A total above that Free Funds cell is 409 INSUFFICIENT_FUNDS and writes nothing. Free Funds as a line, a Budget twice and an amount outside 1 to 999999999999 are 400 field errors on &#x60;lines[i]&#x60;; an archived Budget or account is 409 ARCHIVED, a tracking account 400 ENVELOPE_NOT_ALLOWED, a Wallet with active Pockets 409 ACCOUNT_HAS_POCKETS. &#x60;occurredAt&#x60; defaults to now. &#x60;Idempotency-Key&#x60; is required. 
  ///
  /// Parameters:
  /// * [allocationCreate] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [idempotencyKey] - UUID the client chooses per submission and reuses when it retries it (ADR-0007). Required by every endpoint that creates a journal. Declared optional here because the server answers a missing key with 428 IDEMPOTENCY_KEY_REQUIRED and a malformed one with 400 (field Idempotency-Key). The same key with the same request replays the first response for 24 hours; the same key with another request is 422 IDEMPOTENCY_KEY_REUSED.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [JournalDetail] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<JournalDetail>> createAllocation({ 
    required AllocationCreate allocationCreate,
    String? xClient,
    String? idempotencyKey,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/allocations';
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
      const _type = FullType(AllocationCreate);
      _bodyData = _serializers.serialize(allocationCreate, specifiedType: _type);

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

    JournalDetail? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(JournalDetail),
      ) as JournalDetail;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<JournalDetail>(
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

  /// Suggested amounts for the Budgets of an account (Fill shortfalls)
  /// Per active Budget what the account&#39;s cell lacks (FR-TRF-08): for a Budget with a limit, what it may still spend in its window less what its cell on this account holds; for a SAVINGS Budget with a target date, &#x60;requiredPerPeriodMinor&#x60; (BR-29). Budgets that lack nothing are left out; nothing is capped by Free Funds, the client compares the total with it. A tracking account has none. 
  ///
  /// Parameters:
  /// * [accountId] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AllocationShortfalls] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AllocationShortfalls>> getAllocationShortfalls({ 
    required String accountId,
    String? xClient,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/allocations/shortfalls';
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

    final _queryParameters = <String, dynamic>{
      r'accountId': encodeQueryParameter(_serializers, accountId, const FullType(String)),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    AllocationShortfalls? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(AllocationShortfalls),
      ) as AllocationShortfalls;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AllocationShortfalls>(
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

  /// The last allocation of an account (Repeat last)
  /// The Budget lines of the newest allocation of the account that is not voided (FR-TRF-07); an amended allocation counts through its newest version, and archived Budgets are left out. An account without one answers 200 with empty &#x60;lines&#x60; and no &#x60;journalId&#x60;. 
  ///
  /// Parameters:
  /// * [accountId] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [LastAllocation] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<LastAllocation>> getLastAllocation({ 
    required String accountId,
    String? xClient,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/allocations/last';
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

    final _queryParameters = <String, dynamic>{
      r'accountId': encodeQueryParameter(_serializers, accountId, const FullType(String)),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    LastAllocation? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(LastAllocation),
      ) as LastAllocation;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<LastAllocation>(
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
