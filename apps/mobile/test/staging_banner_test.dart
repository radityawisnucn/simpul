import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/config.dart';

import 'support/fake_auth_repository.dart';
import 'support/pump_app.dart';

final _banner = find.byWidgetPredicate(
  (w) => w is Banner && w.message == 'STAGING',
);

void main() {
  test('a build is staging by its APP_ENV define or its Android flavor', () {
    expect(isStagingBuild(appEnv: 'staging', flavor: null), isTrue);
    expect(isStagingBuild(appEnv: 'local', flavor: 'staging'), isTrue);
    expect(isStagingBuild(appEnv: 'local', flavor: null), isFalse);
    expect(isStagingBuild(appEnv: 'prod', flavor: 'prod'), isFalse);
  });

  testWidgets('the staging build shows the STAGING banner', (tester) async {
    await pumpApp(
      tester,
      FakeAuthRepository(),
      overrides: [stagingBuildProvider.overrideWithValue(true)],
    );

    expect(_banner, findsOneWidget);
  });

  testWidgets('any other build shows none', (tester) async {
    await pumpApp(tester, FakeAuthRepository());

    expect(_banner, findsNothing);
  });
}
