import 'dart:convert';

import 'package:dio/dio.dart';

/// The problem+json `code` of a failed API call, or null for anything else.
String? problemCode(Object error) {
  if (error is! DioException) return null;
  var data = error.response?.data;
  if (data is String && data.isNotEmpty) {
    try {
      data = jsonDecode(data);
    } on FormatException {
      return null;
    }
  }
  return data is Map && data['code'] is String ? data['code'] as String : null;
}
