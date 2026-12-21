import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // Debug and profile manifests grant INTERNET; only the main one reaches release APKs.
  test('release APK may use the network', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    expect(manifest, contains('android.permission.INTERNET'));
  });

  // A phone trial talks plain HTTP to the API on the developer's Mac; a release APK never may.
  test('only debug and profile builds allow cleartext HTTP', () {
    String manifest(String flavor) =>
        File('android/app/src/$flavor/AndroidManifest.xml').readAsStringSync();
    const flag = 'android:usesCleartextTraffic="true"';
    expect(manifest('debug'), contains(flag));
    expect(manifest('profile'), contains(flag));
    expect(manifest('main'), isNot(contains('usesCleartextTraffic')));
  });
}
