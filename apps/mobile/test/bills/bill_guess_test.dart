import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/bills/domain/bill.dart';
import 'package:simpul/features/bills/domain/bill_finder.dart';
import 'package:simpul/features/bills/domain/bill_guess.dart';
import 'package:simpul/features/record/presentation/categories.dart';

Spent _spent(String name, int amount, DateTime on, [String currency = 'IDR']) =>
    (name: name, amountMinor: amount, currency: currency, on: on);

void main() {
  test('a name says what a bill is', () {
    for (final (name, category, cycle, kind) in [
      ('Netflix', 'subscriptions.video', BillCycle.monthly, BillKind.expense),
      ('YouTube Music', 'subscriptions.music', BillCycle.monthly, null),
      ('youtube premium', 'subscriptions.video', BillCycle.monthly, null),
      ('Listrik PLN', 'bills_utilities.electricity', BillCycle.monthly, null),
      ('BPJS Kesehatan', 'health.insurance', BillCycle.monthly, null),
      ('Pajak motor', 'fees_admin.taxes', BillCycle.yearly, null),
      ('KPR', 'installments.mortgage', BillCycle.monthly, null),
      ('Gaji', 'salary', BillCycle.monthly, BillKind.income),
      ('Gaji ART', 'housing.helper', BillCycle.monthly, BillKind.expense),
    ]) {
      final g = guessBill(name)!;
      expect((g.category, g.cycle), (category, cycle), reason: name);
      if (kind != null) expect(g.kind, kind, reason: name);
    }
    for (final name in ['', 'Arisan', 'Netflixan']) {
      expect(guessBill(name), isNull, reason: name);
    }
    expect(billsLike('net'), ['Netflix']);
    expect(billsLike('Netflix'), isEmpty);
    expect(billsLike('n'), isEmpty);
  });

  // A guess names a category the app and the server know.
  test('every offered service is recognised, under a known category', () {
    for (final text in ['ne', 'sp', 'yo', 'di', 'cl', 'in', 'li', 'bp', 'gy']) {
      for (final name in billsLike(text, limit: 50)) {
        final category = guessBill(name)?.category;
        expect(category, isNotNull, reason: name);
        expect(
          expenseCategories.keys.contains(category) ||
              partsOfCategory(category!).contains(category),
          isTrue,
          reason: '$name: $category',
        );
      }
    }
  });

  group('found in the history', () {
    final today = DateTime(2026, 12, 30);
    List<(String, BillCycle, DateTime)> find(
      List<Spent> spent, [
      List<String> known = const [],
    ]) => [
      for (final f in findBills(spent, known: known, today: today))
        (f.name, f.cycle, f.next),
    ];

    test('a subscription after one payment, a service after two', () {
      expect(find([_spent('Spotify', 54990, DateTime(2026, 12, 12))]), [
        ('Spotify', BillCycle.monthly, DateTime(2027, 1, 12)),
      ]);
      expect(find([_spent('PLN', 300000, DateTime(2026, 12, 5))]), isEmpty);
      expect(
        find([
          _spent('PLN', 300000, DateTime(2026, 11, 5)),
          _spent('pln', 410000, DateTime(2026, 12, 6)),
        ]),
        [('pln', BillCycle.monthly, DateTime(2027, 1, 6))],
      );
    });

    test('anything else needs three alike at a steady pace', () {
      List<Spent> arisan(List<int> days, List<int> amounts) => [
        for (final (i, d) in days.indexed)
          _spent('Arisan', amounts[i], DateTime(2026, 10, d)),
      ];
      expect(find(arisan([10, 41, 71], [100, 100, 110])), [
        ('Arisan', BillCycle.monthly, DateTime(2027, 1, 10)),
      ]);
      expect(find(arisan([41, 71], [100, 100])), isEmpty);
      expect(find(arisan([10, 41, 71], [100, 100, 300])), isEmpty);
      expect(find(arisan([10, 50, 71], [100, 100, 100])), isEmpty);
      expect(find(arisan([64, 71, 78, 85], [100, 100, 100, 100])), [
        ('Arisan', BillCycle.weekly, DateTime(2026, 12, 31)),
      ]);
    });

    test('not one in the list, waved away, stopped or without a name', () {
      final spotify = _spent('Spotify', 54990, DateTime(2026, 12, 12));
      expect(find([spotify], ['spotify ']), isEmpty);
      expect(find([_spent('Netflix', 1, DateTime(2026, 10, 1))]), isEmpty);
      expect(find([_spent(' ', 1, DateTime(2026, 12, 1))]), isEmpty);
      expect(find([_spent('Gaji', 1, DateTime(2026, 12, 1))]), isEmpty);
    });
  });
}
