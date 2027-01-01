//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:simpul_api/src/api_util.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:simpul_api/src/model/problem.dart';
import 'package:simpul_api/src/model/report_cashflow.dart';
import 'package:simpul_api/src/model/report_categories.dart';
import 'package:simpul_api/src/model/report_ratio.dart';
import 'package:simpul_api/src/model/report_streak.dart';
import 'package:simpul_api/src/model/report_summary.dart';

class ReportsApi {

  final Dio _dio;

  final Serializers _serializers;

  const ReportsApi(this._dio, this._serializers);

  /// Inflow and outflow per day, week or month
  /// &#x60;from&#x60; and &#x60;to&#x60; are local dates, both included, at most 366 days apart (400 VALIDATION_FAILED: &#x60;to&#x60; BEFORE_FROM or RANGE_TOO_LONG, &#x60;granularity&#x60; INVALID). One entry per bucket from the bucket of &#x60;from&#x60; to the bucket of &#x60;to&#x60;, zero when nothing happened, so an empty history is a series of zeros. &#x60;start&#x60; is the first day of the bucket: the day, the Monday of the week or the 1st of the month; the first bucket may start before &#x60;from&#x60; and counts only days inside the range. Counting rules, foreign currency and &#x60;approximated&#x60; are those of the summary; the figures are in the base currency. 
  ///
  /// Parameters:
  /// * [from] 
  /// * [to] 
  /// * [granularity] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [accountId] - Only this account and its Pockets; an account that is not the user's is 404.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ReportCashflow] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ReportCashflow>> getReportCashflow({ 
    required Date from,
    required Date to,
    required String granularity,
    String? xClient,
    String? accountId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/reports/cashflow';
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
      r'from': encodeQueryParameter(_serializers, from, const FullType(Date)),
      r'to': encodeQueryParameter(_serializers, to, const FullType(Date)),
      r'granularity': encodeQueryParameter(_serializers, granularity, const FullType(String)),
      if (accountId != null) r'accountId': encodeQueryParameter(_serializers, accountId, const FullType(String)),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    ReportCashflow? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(ReportCashflow),
      ) as ReportCashflow;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ReportCashflow>(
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

  /// Spending per category
  /// BR-49. EXPENSE journals from &#x60;from&#x60; to &#x60;to&#x60;, local dates, both included, at most 366 days apart (400 VALIDATION_FAILED: &#x60;to&#x60; BEFORE_FROM or RANGE_TOO_LONG), largest first. Voided spending is netted out under the category its original has now, and a category with nothing left is not listed. Foreign currency and &#x60;approximated&#x60; are those of the summary; the figures are in the base currency. 
  ///
  /// Parameters:
  /// * [from] 
  /// * [to] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [type] - Which journals; with INCOME `spentMinor` is what was received.
  /// * [accountId] - Only this account and its Pockets; an account that is not the user's is 404.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ReportCategories] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ReportCategories>> getReportCategories({ 
    required Date from,
    required Date to,
    String? xClient,
    String? type = 'EXPENSE',
    String? accountId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/reports/categories';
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
      r'from': encodeQueryParameter(_serializers, from, const FullType(Date)),
      r'to': encodeQueryParameter(_serializers, to, const FullType(Date)),
      if (type != null) r'type': encodeQueryParameter(_serializers, type, const FullType(String)),
      if (accountId != null) r'accountId': encodeQueryParameter(_serializers, accountId, const FullType(String)),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    ReportCategories? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(ReportCategories),
      ) as ReportCategories;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ReportCategories>(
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

  /// Spending and saving by Budget kind against the target ratio
  /// BR-39. Spending of the current income period on NEEDS and WANTS Budgets, voided spending netted out, and what was set aside in SAVINGS Budgets: the net moved into them, expenses from them left out, never below zero. &#x60;shareTenths&#x60; is the kind&#39;s part of the three together in tenths of a percent (333 is 33.3%), computed in integer math and rounded half to even; with nothing spent or set aside every share is 0. Spending from Free Funds or a tracking account is &#x60;unassignedMinor&#x60; and no part of the shares. &#x60;targetPercent&#x60; is the user&#39;s ratio. The data comes whatever the &#x60;showRatioCard&#x60; setting says: it only hides the card on the client. Foreign-currency spending is converted as in the summary and counts as unassigned. 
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
  /// Returns a [Future] containing a [Response] with a [ReportRatio] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ReportRatio>> getReportRatio({ 
    String? xClient,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/reports/ratio';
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

    ReportRatio? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(ReportRatio),
      ) as ReportRatio;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ReportRatio>(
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

  /// Days in a row with something recorded
  /// BR-50. A day counts when the user recorded at least one journal on it: the local date it was entered, not &#x60;occurredAt&#x60;, so a backdated entry counts today. Opening balances, allocations, voids, edits of an earlier journal and journals the system writes do not count; a later edit or void takes nothing away. &#x60;days&#x60; lists the counting days from &#x60;from&#x60; to &#x60;to&#x60;, both included, at most 366 days apart (400 VALIDATION_FAILED: &#x60;to&#x60; BEFORE_FROM or RANGE_TOO_LONG); the other figures cover the whole history. 
  ///
  /// Parameters:
  /// * [from] 
  /// * [to] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ReportStreak] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ReportStreak>> getReportStreak({ 
    required Date from,
    required Date to,
    String? xClient,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/reports/streak';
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
      r'from': encodeQueryParameter(_serializers, from, const FullType(Date)),
      r'to': encodeQueryParameter(_serializers, to, const FullType(Date)),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    ReportStreak? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(ReportStreak),
      ) as ReportStreak;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ReportStreak>(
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

  /// Net worth and the inflow and outflow of the current income period
  /// &#x60;netWorthMinor&#x60; adds the balances of the active accounts, Wallets and tracking accounts alike, in &#x60;displayCurrency&#x60;; a Wallet that has Pockets holds nothing itself, so its Pockets are counted once. Assets and debts join it with TKT-20. &#x60;periodInflowMinor&#x60; and &#x60;periodOutflowMinor&#x60; are INCOME and EXPENSE journals in the income period that holds today (BR-21), by their local date (BR-20), voided journals netted out (BR-24) and an amended journal counted once; transfers, allocations, adjustments and opening balances are no flow (BR-35). &#x60;freeFundsTotalMinor&#x60; is Free Funds on budgeted, active accounts.  A journal in another currency than &#x60;displayCurrency&#x60; is converted on its own with BR-28 at the reference rate whose rate date is the latest on or before the journal&#39;s local date (BR-35); when none is that early, the oldest stored rate is used and &#x60;approximated&#x60; is true. A foreign expense has no Budget, so the ratio counts it as unassigned. When no rate is stored at all, the journal is left out: &#x60;foreignCurrencyExcluded&#x60; is true and &#x60;excludedJournalCount&#x60; counts the live journals of the period concerned. Net worth and &#x60;freeFundsTotalMinor&#x60; convert each account in another currency at the latest rate (BR-32); an account that holds money while no rate is stored is left out and sets &#x60;foreignCurrencyExcluded&#x60;. &#x60;displayCurrency&#x60; is IDR or USD; any other code is 400 VALIDATION_FAILED with code UNSUPPORTED. 
  ///
  /// Parameters:
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [displayCurrency] - Defaults to the base currency.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ReportSummary] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ReportSummary>> getReportSummary({ 
    String? xClient,
    String? displayCurrency,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/reports/summary';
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
      if (displayCurrency != null) r'displayCurrency': encodeQueryParameter(_serializers, displayCurrency, const FullType(String)),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    ReportSummary? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(ReportSummary),
      ) as ReportSummary;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ReportSummary>(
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
