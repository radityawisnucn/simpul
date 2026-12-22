import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/cards/presentation/cards_messages.dart';
import 'package:simpul/l10n/gen/app_localizations_id.dart';

import '../support/fake_auth_repository.dart';

void main() {
  test('a rate limit on a card call says how long to wait', () {
    final error = problemError(429, 'RATE_LIMITED', retryAfter: '30');
    expect(
      cardsFailureText(AppLocalizationsId(), error),
      'Terlalu banyak percobaan. Coba lagi dalam 30 detik.',
    );
  });
}
