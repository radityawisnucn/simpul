import 'package:dio/dio.dart';

/// Android keeps the refresh token in secure storage; nothing to set on dio.
void configureCredentials(Dio dio) {}
