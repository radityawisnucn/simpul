//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:simpul_api/src/model/problem.dart';

class ExportApi {

  final Dio _dio;

  final Serializers _serializers;

  const ExportApi(this._dio, this._serializers);

  /// Export the user&#39;s journals and postings as CSV (FR-SYS-08)
  /// UTF-8 CSV with a header row and one row per posting of every journal of the user, reversals and amendments included, oldest first. Columns: &#x60;journal_id&#x60;, &#x60;occurred_at&#x60; (RFC 3339 in the user&#39;s time zone), &#x60;type&#x60;, &#x60;note&#x60;, &#x60;category&#x60; (code), &#x60;source&#x60;, &#x60;fx_rate&#x60;, &#x60;reversal_of&#x60;, &#x60;amends_id&#x60;, &#x60;reversed_at&#x60;, &#x60;account&#x60;, &#x60;budget&#x60;, &#x60;amount_minor&#x60; (signed integer in minor units), &#x60;currency&#x60;. A text cell that starts with &#x60;&#x3D;&#x60;, &#x60;+&#x60;, &#x60;-&#x60;, &#x60;@&#x60;, a tab or a carriage return is prefixed with an apostrophe against spreadsheet formula injection; &#x60;amount_minor&#x60; is a number and is not changed. The file name in &#x60;Content-Disposition&#x60; carries the user&#39;s local date. No paging: the whole history is one file. 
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
  /// Returns a [Future] containing a [Response] with a [String] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<String>> exportJournalsCsv({ 
    String? xClient,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/export/journals.csv';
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

    String? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : rawResponse as String;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<String>(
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
