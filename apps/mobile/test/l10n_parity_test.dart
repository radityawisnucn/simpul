import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Set<String> _keys(String file) =>
    (jsonDecode(File(file).readAsStringSync()) as Map<String, dynamic>).keys
        .where((k) => !k.startsWith('@'))
        .toSet();

void main() {
  test('app_id.arb and app_en.arb define the same keys', () {
    final id = _keys('lib/l10n/app_id.arb');
    final en = _keys('lib/l10n/app_en.arb');
    expect(
      id.difference(en).union(en.difference(id)),
      isEmpty,
      reason:
          'only in id: ${id.difference(en)}; only in en: ${en.difference(id)}',
    );
  });
}
