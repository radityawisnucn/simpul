import 'dart:convert';

import 'package:dio/dio.dart';

/// The problem+json body of a failed API call, or null for anything else.
Map<Object?, Object?>? _problem(Object error) {
  if (error is! DioException) return null;
  var data = error.response?.data;
  if (data is String && data.isNotEmpty) {
    try {
      data = jsonDecode(data);
    } on FormatException {
      return null;
    }
  }
  return data is Map ? data : null;
}

/// The problem+json `code` of a failed API call, or null for anything else.
String? problemCode(Object error) {
  final code = _problem(error)?['code'];
  return code is String ? code : null;
}

/// `field → code` from a VALIDATION_FAILED problem's `errors`; empty otherwise.
Map<String, String> fieldErrors(Object error) {
  final errors = _problem(error)?['errors'];
  return {
    if (errors is List)
      for (final e in errors)
        if (e is Map && e['field'] is String && e['code'] is String)
          e['field'] as String: e['code'] as String,
  };
}

/// Seconds from `Retry-After` on a 429 `RATE_LIMITED`; null when absent or not a number.
int? retryAfterSeconds(Object error) {
  if (problemCode(error) != 'RATE_LIMITED') return null;
  final raw = (error as DioException).response?.headers.value('retry-after');
  final seconds = raw == null ? null : int.tryParse(raw);
  return seconds != null && seconds > 0 ? seconds : null;
}
