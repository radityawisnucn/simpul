import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/record/domain/quick_entry.dart';

const _accounts = [
  QuickCandidate(['Jago', 'Utama']),
  QuickCandidate(['BCA', 'Harian']),
  QuickCandidate(['BCA', 'Belanja']),
  QuickCandidate(['GoPay']),
  QuickCandidate(['Wise', 'Dolar'], exponent: 2),
];
const _budgets = [
  QuickCandidate(['Makan']),
  QuickCandidate(['Makan malam']),
  QuickCandidate(['Ongkos']),
];
const _categories = [
  QuickCandidate(['Groceries']),
  QuickCandidate(['Transport']),
];

QuickEntry _parse(String line, {int fallbackExponent = 0}) => parseQuickEntry(
  line,
  accounts: _accounts,
  budgets: _budgets,
  categories: _categories,
  fallbackExponent: fallbackExponent,
);

void main() {
  // line, amount, account, budget, category, daysAgo, note
  final table = <(String, int?, int?, int?, int?, int?, String)>[
    // Amount forms (IDR, exponent 0).
    ('kopi 25000', 25000, null, null, null, null, 'kopi'),
    ('kopi 25.000', 25000, null, null, null, null, 'kopi'),
    ('kopi 25k', 25000, null, null, null, null, 'kopi'),
    ('kopi 25K', 25000, null, null, null, null, 'kopi'),
    ('kopi 25rb', 25000, null, null, null, null, 'kopi'),
    ('kopi 25ribu', 25000, null, null, null, null, 'kopi'),
    // As speech recognisers write it.
    ('kopi 25 ribu', 25000, null, null, null, null, 'kopi'),
    ('kopi 1,5 juta kemarin', 1500000, null, null, null, 1, 'kopi'),
    ('kopi Rp 25.000', 25000, null, null, null, null, 'kopi'),
    ('juta 5', 5, null, null, null, null, 'juta'),
    ('kopi 1,5jt', 1500000, null, null, null, null, 'kopi'),
    ('kopi 1.5jt', 1500000, null, null, null, null, 'kopi'),
    ('kopi 2jt', 2000000, null, null, null, null, 'kopi'),
    ('kopi 3juta', 3000000, null, null, null, null, 'kopi'),
    ('kopi 1.250.000', 1250000, null, null, null, null, 'kopi'),
    ('kopi Rp25.000', 25000, null, null, null, null, 'kopi'),
    ('kopi 25k,', 25000, null, null, null, null, 'kopi'),
    ('25k kopi', 25000, null, null, null, null, 'kopi'),
    ('25k', 25000, null, null, null, null, ''),
    ('☕ 25k', 25000, null, null, null, null, '☕'),
    // Not an amount: stays in the note.
    ('kopi 25,5', null, null, null, null, null, 'kopi 25,5'),
    ('kopi 1,2345k', null, null, null, null, null, 'kopi 1,2345k'),
    ('kopi 0', null, null, null, null, null, 'kopi 0'),
    ('kopi 1000000000000', null, null, null, null, null, 'kopi 1000000000000'),
    ('kopi 25kk', null, null, null, null, null, 'kopi 25kk'),
    // Several numbers: the largest is the amount.
    ('beli 2 kopi 50k', 50000, null, null, null, null, 'beli 2 kopi'),
    ('beli 2 kopi 50000', 50000, null, null, null, null, 'beli 2 kopi'),
    ('25k 30k', 30000, null, null, null, null, '25k'),
    // Dates.
    ('kopi kemarin', null, null, null, null, 1, 'kopi'),
    ('kopi yesterday', null, null, null, null, 1, 'kopi'),
    ('kopi hari ini', null, null, null, null, 0, 'kopi'),
    ('kopi today', null, null, null, null, 0, 'kopi'),
    ('kopi KEMARIN', null, null, null, null, 1, 'kopi'),
    ('kopi hari', null, null, null, null, null, 'kopi hari'),
    // Account: name or institution, whole word, longest match.
    ('kopi 25k gopay kemarin', 25000, 3, null, null, 1, 'kopi'),
    ('kopi 25k GOPAY', 25000, 3, null, null, null, 'kopi'),
    ('kopi jago', null, 0, null, null, null, 'kopi'),
    ('kopi utama', null, 0, null, null, null, 'kopi'),
    ('kopi di jago utama', null, 0, null, null, null, 'kopi di'),
    ('kopi bca belanja', null, 2, null, null, null, 'kopi'),
    ('kopi bca', null, null, null, null, null, 'kopi bca'),
    ('kopi gopayy', null, null, null, null, null, 'kopi gopayy'),
    ('kopi gopay,', null, 3, null, null, null, 'kopi'),
    ('kopi gopay jago', null, null, null, null, null, 'kopi gopay jago'),
    // Budget and category.
    ('makan 25k', 25000, null, 0, null, null, ''),
    ('makan malam 25k', 25000, null, 1, null, null, ''),
    ('nasi ongkos 10k', 10000, null, 2, null, null, 'nasi'),
    ('bensin transport 20k', 20000, null, null, 1, null, 'bensin'),
    ('groceries 30k jago', 30000, 0, null, 0, null, ''),
    ('ongkos transport 5k', 5000, null, 2, 1, null, ''),
    // Dollars: the account sets the exponent.
    ('lunch 12,50 wise', 1250, 4, null, null, null, 'lunch'),
    ('lunch 12.50 wise', 1250, 4, null, null, null, 'lunch'),
    ('lunch 12 wise', 1200, 4, null, null, null, 'lunch'),
    ('lunch 25k wise', 2500000, 4, null, null, null, 'lunch'),
    ('lunch 1.500 wise', 150000, 4, null, null, null, 'lunch'),
    ('lunch 1,5jt wise', 150000000, 4, null, null, null, 'lunch'),
    // Nothing to read, and no throw.
    ('', null, null, null, null, null, ''),
    ('   ', null, null, null, null, null, ''),
    ('!!!@@@', null, null, null, null, null, '!!!@@@'),
    ('kopi gopay', null, 3, null, null, null, 'kopi'),
    // One line only.
    ('kopi 25k\nteh 10k', 25000, null, null, null, null, 'kopi'),
    ('\nkopi 25k', 25000, null, null, null, null, 'kopi'),
  ];

  for (final (line, amount, account, budget, category, days, note) in table) {
    test('"${line.replaceAll('\n', r'\n')}"', () {
      final r = _parse(line);
      expect(
        (r.amountMinor, r.account, r.budget, r.category, r.daysAgo, r.note),
        (amount, account, budget, category, days, note),
      );
    });
  }

  test('where no day can be set, the day word stays in the note', () {
    final r = parseQuickEntry('kopi 25k kemarin', dates: false);
    expect((r.daysAgo, r.amountMinor, r.note), (null, 25000, 'kopi kemarin'));
  });

  test('without an account the screen account sets the exponent', () {
    expect(_parse('lunch 12,50', fallbackExponent: 2).amountMinor, 1250);
    expect(_parse('lunch 12,50').amountMinor, isNull);
  });

  test('two Budgets of the same name leave the Budget unset', () {
    final r = parseQuickEntry(
      'makan 5k',
      budgets: const [
        QuickCandidate(['Makan']),
        QuickCandidate(['Makan']),
      ],
    );
    expect((r.budget, r.note), (null, 'makan'));
  });

  test('a word goes to the Budget before the category', () {
    final r = parseQuickEntry(
      'makan siang 20k',
      budgets: const [
        QuickCandidate(['Makan']),
      ],
      categories: const [
        QuickCandidate(['Makan siang']),
      ],
    );
    expect((r.budget, r.category), (0, null));
  });
}
