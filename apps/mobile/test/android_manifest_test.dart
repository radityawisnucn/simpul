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
}
