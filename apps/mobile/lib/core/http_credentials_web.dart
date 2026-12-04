import 'package:dio/browser.dart';
import 'package:dio/dio.dart';

/// Web sends the `simpul_refresh` cookie, and the API only accepts cookie
/// requests that also carry `X-Requested-With: simpul` (CSRF guard).
void configureCredentials(Dio dio) {
  dio.httpClientAdapter = BrowserHttpClientAdapter(withCredentials: true);
  dio.options.headers['X-Requested-With'] = 'simpul';
}
