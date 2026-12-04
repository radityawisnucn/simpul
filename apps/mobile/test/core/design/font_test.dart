import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/tokens.g.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Plus Jakarta Sans is bundled in every weight the tokens use', () async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    final family = manifest.cast<Map<String, dynamic>>().singleWhere(
      (f) => f['family'] == SimpulType.body.fontFamily,
    );
    final weights = (family['fonts'] as List)
        .map((f) => (f as Map<String, dynamic>)['weight'] ?? 400)
        .toSet();
    expect(weights, containsAll([400, 500, 600, 700]));
  });
}
