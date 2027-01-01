import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/report/domain/span.dart';

void main() {
  test('months before a day stay inside a shorter month', () {
    expect(monthsBefore(DateTime(2026, 12, 29), 3), DateTime(2026, 9, 29));
    expect(monthsBefore(DateTime(2026, 5, 31), 3), DateTime(2026, 2, 28));
    expect(monthsBefore(DateTime(2026, 1, 15), 3), DateTime(2025, 10, 15));
  });
}
