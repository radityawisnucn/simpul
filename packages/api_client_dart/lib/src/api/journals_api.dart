//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:simpul_api/src/api_util.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:simpul_api/src/model/expense_create.dart';
import 'package:simpul_api/src/model/income_create.dart';
import 'package:simpul_api/src/model/journal_amend.dart';
import 'package:simpul_api/src/model/journal_detail.dart';
import 'package:simpul_api/src/model/journal_list.dart';
import 'package:simpul_api/src/model/journal_result.dart';
import 'package:simpul_api/src/model/journal_update.dart';
import 'package:simpul_api/src/model/problem.dart';
import 'package:simpul_api/src/model/transfer_result.dart';

class JournalsApi {

  final Dio _dio;

  final Serializers _serializers;

  const JournalsApi(this._dio, this._serializers);

  /// Edit a journal
  /// Reverses the journal (BR-06) and records the corrected one of the same type with &#x60;amendsId&#x60;, in one transaction. The body replaces the journal in full. For INCOME, EXPENSE, ENVELOPE_TRANSFER, ACCOUNT_TRANSFER, FX_TRANSFER (plus amountInMinor) and ALLOCATION (accountId and lines, no amountMinor); other types answer 409 NOT_REVERSIBLE. &#x60;categoryId&#x60; is for INCOME and EXPENSE and replaces the category of the original; without it the new journal keeps that one. Balances are checked on the net result. &#x60;Idempotency-Key&#x60; is required. 
  ///
  /// Parameters:
  /// * [id] 
  /// * [journalAmend] 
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
  Future<Response<TransferResult>> amendJournal({ 
    required String id,
    required JournalAmend journalAmend,
    String? xClient,
    String? idempotencyKey,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/journals/{id}/amend'.replaceAll('{' r'id' '}', Uri.encodeComponent(encodeQueryParameter(_serializers, id, const FullType(String)).toString()),);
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
      const _type = FullType(JournalAmend);
      _bodyData = _serializers.serialize(journalAmend, specifiedType: _type);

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

  /// Record an expense
  /// Takes money from a cell of the account (Free Funds when &#x60;envelopeId&#x60; is absent); an overspent cell is allowed and warns. &#x60;Idempotency-Key&#x60; is required. 
  ///
  /// Parameters:
  /// * [expenseCreate] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [idempotencyKey] - UUID the client chooses per submission and reuses when it retries it (ADR-0007). Required by every endpoint that creates a journal. Declared optional here because the server answers a missing key with 428 IDEMPOTENCY_KEY_REQUIRED and a malformed one with 400 (field Idempotency-Key). The same key with the same request replays the first response for 24 hours; the same key with another request is 422 IDEMPOTENCY_KEY_REUSED.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [JournalResult] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<JournalResult>> createExpense({ 
    required ExpenseCreate expenseCreate,
    String? xClient,
    String? idempotencyKey,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/journals/expense';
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
      const _type = FullType(ExpenseCreate);
      _bodyData = _serializers.serialize(expenseCreate, specifiedType: _type);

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

    JournalResult? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(JournalResult),
      ) as JournalResult;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<JournalResult>(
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

  /// Record income
  /// Adds money to the account&#39;s Free Funds cell, or to a tracking account. &#x60;Idempotency-Key&#x60; is required. 
  ///
  /// Parameters:
  /// * [incomeCreate] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [idempotencyKey] - UUID the client chooses per submission and reuses when it retries it (ADR-0007). Required by every endpoint that creates a journal. Declared optional here because the server answers a missing key with 428 IDEMPOTENCY_KEY_REQUIRED and a malformed one with 400 (field Idempotency-Key). The same key with the same request replays the first response for 24 hours; the same key with another request is 422 IDEMPOTENCY_KEY_REUSED.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [JournalResult] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<JournalResult>> createIncome({ 
    required IncomeCreate incomeCreate,
    String? xClient,
    String? idempotencyKey,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/journals/income';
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
      const _type = FullType(IncomeCreate);
      _bodyData = _serializers.serialize(incomeCreate, specifiedType: _type);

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

    JournalResult? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(JournalResult),
      ) as JournalResult;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<JournalResult>(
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

  /// One journal with its postings and correction links
  /// 
  ///
  /// Parameters:
  /// * [id] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [JournalDetail] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<JournalDetail>> getJournal({ 
    required String id,
    String? xClient,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/journals/{id}'.replaceAll('{' r'id' '}', Uri.encodeComponent(encodeQueryParameter(_serializers, id, const FullType(String)).toString()),);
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

  /// History, newest first
  /// Newest first: by &#x60;occurredAt&#x60;, then the time recorded, then reversals below the rest of that instant, then id (BR-45). Filters combine; with both &#x60;accountId&#x60; and &#x60;envelopeId&#x60; one posting must match both. &#x60;accountId&#x60; also covers the Pockets of a Wallet and adds &#x60;runningBalanceMinor&#x60;, so this is the account history (FR-ACC-03). Amended journals and the reversals the amendments posted are left out; the newest journal of the chain carries the original amount (BR-07). A voided journal and its REVERSAL are both listed. Repeat the same filters when following &#x60;nextCursor&#x60;. 
  ///
  /// Parameters:
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [accountId] 
  /// * [envelopeId] 
  /// * [type] - A journal type, as `Journal.type`; another value is 400 VALIDATION_FAILED.
  /// * [from] - First day of `occurredAt` in the user's timezone, inclusive.
  /// * [to] - Last day of `occurredAt` in the user's timezone, inclusive; not before `from`.
  /// * [spentOn] - Only spending under these categories as BR-49 counts it, a reversal under the category its original has now. Category codes with commas between them, or `none` for spending without one; an unknown code matches nothing.
  /// * [earnedOn] - The same for income; not together with `spentOn` (400 VALIDATION_FAILED).
  /// * [q] - Text contained in the note or in the place of a posting (institution, Wallet, Pocket and Budget, one space between them), ignoring case (ADR-0048).
  /// * [qCategories] - With `q`, a journal under one of these categories matches too, a reversal under the category its original has now. Category codes with commas between them, the ones whose name in the user's language contains `q`; ignored without `q`.
  /// * [limit] 
  /// * [cursor] - `nextCursor` of the previous page; opaque.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [JournalList] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<JournalList>> listJournals({ 
    String? xClient,
    String? accountId,
    String? envelopeId,
    String? type,
    Date? from,
    Date? to,
    String? spentOn,
    String? earnedOn,
    String? q,
    String? qCategories,
    int? limit = 20,
    String? cursor,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/journals';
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
      if (accountId != null) r'accountId': encodeQueryParameter(_serializers, accountId, const FullType(String)),
      if (envelopeId != null) r'envelopeId': encodeQueryParameter(_serializers, envelopeId, const FullType(String)),
      if (type != null) r'type': encodeQueryParameter(_serializers, type, const FullType(String)),
      if (from != null) r'from': encodeQueryParameter(_serializers, from, const FullType(Date)),
      if (to != null) r'to': encodeQueryParameter(_serializers, to, const FullType(Date)),
      if (spentOn != null) r'spentOn': encodeQueryParameter(_serializers, spentOn, const FullType(String)),
      if (earnedOn != null) r'earnedOn': encodeQueryParameter(_serializers, earnedOn, const FullType(String)),
      if (q != null) r'q': encodeQueryParameter(_serializers, q, const FullType(String)),
      if (qCategories != null) r'qCategories': encodeQueryParameter(_serializers, qCategories, const FullType(String)),
      if (limit != null) r'limit': encodeQueryParameter(_serializers, limit, const FullType(int)),
      if (cursor != null) r'cursor': encodeQueryParameter(_serializers, cursor, const FullType(String)),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    JournalList? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(JournalList),
      ) as JournalList;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<JournalList>(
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

  /// Void a journal
  /// Records a REVERSAL that mirrors every posting at the original &#x60;occurredAt&#x60; and sets &#x60;reversedAt&#x60; on the original. Once per journal; not for REVERSAL or OPENING_BALANCE (409 NOT_REVERSIBLE), nor when an account has changed &#x60;isBudgeted&#x60; since. &#x60;Idempotency-Key&#x60; is required. 
  ///
  /// Parameters:
  /// * [id] 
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
  Future<Response<TransferResult>> reverseJournal({ 
    required String id,
    String? xClient,
    String? idempotencyKey,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/journals/{id}/reverse'.replaceAll('{' r'id' '}', Uri.encodeComponent(encodeQueryParameter(_serializers, id, const FullType(String)).toString()),);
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

  /// Edit the note and category of a journal
  /// Changes the note and the category in place (FR-TXN-05, BR-09); everything else is corrected with reverse or amend. A field that is present is changed, null or an empty note clears it; with neither field the answer is 400 REQUIRED on &#x60;note&#x60;. The category must be of the journal type (400 WRONG_TYPE, UNKNOWN) and only INCOME and EXPENSE journals take one (400 NOT_ALLOWED). Both changes are made together or not at all. A REVERSAL takes no category edit (400 NOT_ALLOWED), and a journal already voided or replaced by an amendment is 409 NOT_REVERSIBLE for one; its note can still change. No &#x60;Idempotency-Key&#x60;. 
  ///
  /// Parameters:
  /// * [id] 
  /// * [journalUpdate] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [JournalDetail] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<JournalDetail>> updateJournal({ 
    required String id,
    required JournalUpdate journalUpdate,
    String? xClient,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/journals/{id}'.replaceAll('{' r'id' '}', Uri.encodeComponent(encodeQueryParameter(_serializers, id, const FullType(String)).toString()),);
    final _options = Options(
      method: r'PATCH',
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
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      const _type = FullType(JournalUpdate);
      _bodyData = _serializers.serialize(journalUpdate, specifiedType: _type);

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

}
