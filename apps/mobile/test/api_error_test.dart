import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/api_error.dart';

import 'support/fake_auth_repository.dart';

void main() {
  group('retryAfterSeconds', () {
    test('reads the header of a 429', () {
      final e = problemError(429, 'RATE_LIMITED', retryAfter: '42');
      expect(retryAfterSeconds(e), 42);
    });

    test('is null without a header, with junk, or on another failure', () {
      expect(retryAfterSeconds(problemError(429, 'RATE_LIMITED')), isNull);
      expect(
        retryAfterSeconds(
          problemError(429, 'RATE_LIMITED', retryAfter: 'soon'),
        ),
        isNull,
      );
      expect(
        retryAfterSeconds(problemError(409, 'ARCHIVED', retryAfter: '5')),
        isNull,
      );
      expect(retryAfterSeconds(StateError('x')), isNull);
    });
  });
}
