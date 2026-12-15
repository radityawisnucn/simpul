import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/idempotency_key.dart';

void main() {
  test('is a UUIDv4 and differs between calls', () {
    final pattern = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );
    final keys = {for (var i = 0; i < 50; i++) newIdempotencyKey()};

    expect(keys, hasLength(50));
    expect(keys.every(pattern.hasMatch), isTrue);
  });
}
