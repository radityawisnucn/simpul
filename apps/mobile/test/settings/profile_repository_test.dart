import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/settings/data/profile_repository.dart';
import 'package:simpul_api/simpul_api.dart';

import '../support/fake_api.dart';

void main() {
  test('setLocale is PATCH /me with only the locale', () async {
    final api = SimpulApi(
      basePathOverride: 'http://api.test',
      interceptors: [],
    );
    final adapter = FakeAdapter(
      (_) async => FakeReply(200, meJson(locale: 'en')),
    );
    api.dio.httpClientAdapter = adapter;

    await ApiProfileRepository(api, 'android').setLocale('en');

    final sent = adapter.requests.single;
    expect(sent.method, 'PATCH');
    expect(sent.path, '/me');
    expect(sent.data, {'locale': 'en'});
  });
}
