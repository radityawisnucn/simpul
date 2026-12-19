//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:simpul_api/src/model/account_transfer_create.dart';
import 'package:simpul_api/src/model/envelope_transfer_create.dart';
import 'package:simpul_api/src/model/fx_transfer_create.dart';
import 'package:simpul_api/src/model/problem.dart';
import 'package:simpul_api/src/model/transfer_result.dart';

class TransfersApi {

  final Dio _dio;

  final Serializers _serializers;

  const TransfersApi(this._dio, this._serializers);

  /// Move money between two accounts
  /// Moves money between two accounts of the same currency; a budgeted side without an envelope uses Free Funds. The source account cannot go below zero. &#x60;Idempotency-Key&#x60; is required. 
  ///
  /// Parameters:
  /// * [accountTransferCreate] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [idempotencyKey] - UUID the client chooses per submission and reuses when it retries it (ADR-0007). Required by every endpoint that creates a journal. Declared optional here because the server answers a missing key with 428 IDEMPOTENCY_KEY_REQUIRED and a malformed one with 400 (field Idempotency-Key). The same key with the same request replays the first response for 24 hours; the same key with another request is 422 IDEMPOTENCY_KEY_REUSED.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [TransferResult] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<TransferResult>> createAccountTransfer({ 
    required AccountTransferCreate accountTransferCreate,
    String? xClient,
    String? idempotencyKey,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/transfers/account';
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
      const _type = FullType(AccountTransferCreate);
      _bodyData = _serializers.serialize(accountTransferCreate, specifiedType: _type);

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

    TransferResult? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(TransferResult),
      ) as TransferResult;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<TransferResult>(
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

  /// Move money between two envelopes of one account
  /// Moves money between two cells of one budgeted account; the account balance does not change. The source cell may go negative and warns. &#x60;Idempotency-Key&#x60; is required. 
  ///
  /// Parameters:
  /// * [envelopeTransferCreate] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [idempotencyKey] - UUID the client chooses per submission and reuses when it retries it (ADR-0007). Required by every endpoint that creates a journal. Declared optional here because the server answers a missing key with 428 IDEMPOTENCY_KEY_REQUIRED and a malformed one with 400 (field Idempotency-Key). The same key with the same request replays the first response for 24 hours; the same key with another request is 422 IDEMPOTENCY_KEY_REUSED.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [TransferResult] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<TransferResult>> createEnvelopeTransfer({ 
    required EnvelopeTransferCreate envelopeTransferCreate,
    String? xClient,
    String? idempotencyKey,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/transfers/envelope';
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
      const _type = FullType(EnvelopeTransferCreate);
      _bodyData = _serializers.serialize(envelopeTransferCreate, specifiedType: _type);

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

    TransferResult? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(TransferResult),
      ) as TransferResult;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<TransferResult>(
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

  /// Move money between a USD and an IDR account
  /// Moves money between two accounts of different currencies (FR-TRF-03). The client sends what leaves the source in its currency and what arrives in the target&#39;s; the implied rate (IDR per USD, ten decimals) is stored on the journal. &#x60;warnings&#x60; holds &#x60;FX_RATE_DEVIATION&#x60; when the implied rate is more than 5% from the reference rate of the day, and nothing when no reference rate exists (BR-33). The source account cannot go below zero. &#x60;Idempotency-Key&#x60; is required. The money keeps no Budget on a side that is budgeted unless &#x60;fromEnvelopeId&#x60; or &#x60;toEnvelopeId&#x60; says so: it leaves from and lands in Free Funds. A tracking side takes no envelope. 
  ///
  /// Parameters:
  /// * [fxTransferCreate] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [idempotencyKey] - UUID the client chooses per submission and reuses when it retries it (ADR-0007). Required by every endpoint that creates a journal. Declared optional here because the server answers a missing key with 428 IDEMPOTENCY_KEY_REQUIRED and a malformed one with 400 (field Idempotency-Key). The same key with the same request replays the first response for 24 hours; the same key with another request is 422 IDEMPOTENCY_KEY_REUSED.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [TransferResult] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<TransferResult>> createFxTransfer({ 
    required FxTransferCreate fxTransferCreate,
    String? xClient,
    String? idempotencyKey,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/transfers/fx';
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
      const _type = FullType(FxTransferCreate);
      _bodyData = _serializers.serialize(fxTransferCreate, specifiedType: _type);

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

    TransferResult? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(TransferResult),
      ) as TransferResult;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<TransferResult>(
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
