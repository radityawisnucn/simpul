import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/record/domain/category_guess.dart';
import 'package:simpul/features/record/domain/quick_entry.dart';
import 'package:simpul/features/record/presentation/categories.dart'
    show expenseCategories, partsOfCategory;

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
    ('kopi di jago utama', null, 0, null, null, null, 'kopi'),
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

  // Thursday 31 December 2026.
  final today = DateTime(2026, 12, 31);

  test('a sum is worked out and kept as it was said', () {
    for (final (line, amount, sum, note) in [
      ('grab 25.000 kali 4', 100000, '25000×4', 'grab'),
      ('grab 25rb x 4', 100000, '25000×4', 'grab'),
      ('grab 25rbx4', 100000, '25000×4', 'grab'),
      ('grab 4x25rb', 100000, '4×25000', 'grab'),
      ('grab 25k * 4', 100000, '25000×4', 'grab'),
      ('grab 25k times 4', 100000, '25000×4', 'grab'),
      ('grab 25 ribu dikali empat', 100000, '25000×4', 'grab'),
      ('makan 300rb bagi 3', 100000, '300000÷3', 'makan'),
      ('dinner 300k divided by three', 100000, '300000÷3', 'dinner'),
      ('dinner 300k split by 3', 100000, '300000÷3', 'dinner'),
      ('dinner 300k/3', 100000, '300000÷3', 'dinner'),
      ('makan 300rb dibagi bertiga', 100000, '300000÷3', 'makan'),
      // Apart from the price, as people say it.
      ('split dinner 300k by 3', 100000, '300000÷3', 'dinner'),
      ('grab 25.000 kemarin kali 4', 100000, '25000×4', 'grab'),
      ('grab 25.000 kemarin 25.000 kali 4', 100000, '25000×4', 'grab'),
      ('kopi 25rb + 10rb', 35000, '25000+10000', 'kopi'),
      ('kopi 50rb dikurangi 5rb', 45000, '50000−5000', 'kopi'),
      ('kopi 100rb / 3', 33333, '100000÷3', 'kopi'),
      ('1,5jt x 2 sewa', 3000000, '1500000×2', 'sewa'),
      // Not sums.
      ('gym 24/7 50rb', 50000, null, 'gym 24/7'),
      ('1x makan 25rb', 25000, null, '1x makan'),
      ('beli 2 kopi 50k', 50000, null, 'beli 2 kopi'),
      ('kopi 25rb / 0', 25000, null, 'kopi / 0'),
    ]) {
      final r = parseQuickEntry(line, today: today);
      expect((r.amountMinor, r.sum, r.note), (amount, sum, note), reason: line);
    }
  });

  test('a sum in dollars counts cents', () {
    final r = _parse('lunch 12.50 x 2 wise');
    expect((r.amountMinor, r.sum, r.account), (2500, null, 4));
  });

  test('amounts in words, in either language and in slang', () {
    for (final (line, amount) in [
      ('kopi dua puluh lima ribu', 25000),
      ('kopi seratus dua puluh ribu', 120000),
      ('kopi sebelas ribu', 11000),
      ('kopi satu setengah juta', 1500000),
      ('kopi setengah juta', 500000),
      ('kopi dua juta lima ratus ribu', 2500000),
      ('coffee twenty five thousand', 25000),
      ('coffee two hundred thousand', 200000),
      ('coffee 25 thousand', 25000),
      ('kopi goceng', 5000),
      ('kopi ceban', 10000),
      ('kopi noban', 20000),
      ('kopi 25 ribu rupiah', 25000),
    ]) {
      final r = parseQuickEntry(line, today: today);
      expect(
        (r.amountMinor, r.note),
        (amount, line.split(' ').first),
        reason: line,
      );
    }
    expect(parseQuickEntry('makan satu porsi').amountMinor, isNull);
  });

  test('no wrong amount is read without a word', () {
    for (final (line, amount, note) in [
      ('sewa 1 juta 500 ribu', 1500000, 'sewa'),
      ('sewa 1jt 500rb', 1500000, 'sewa'),
      ('kopi 25 ribu 500', 25500, 'kopi'),
      ('sewa 2 setengah juta', 2500000, 'sewa'),
      ('sewa satu koma lima juta', 1500000, 'sewa'),
      ('sewa sejuta lima ratus ribu', 1500000, 'sewa'),
      ('rent one hundred and fifty thousand', 150000, 'rent'),
      ('kopi 100rb - 10%', 100000, 'kopi - 10%'),
      ('nasi goreng 25rb tambah 2 telur', 25000, 'nasi goreng tambah 2 telur'),
      ('makan 25rb - 2 orang', 25000, 'makan - 2 orang'),
      ('iphone 15 plus 15jt', 15000000, 'iphone 15 plus'),
      ('kopi 25k 30k', 30000, 'kopi 25k'),
      ('parkir 2000 tanggal 28/12/2026', 2000, 'parkir'),
      ('bayar kos mei 1 juta', 1000000, 'bayar kos mei'),
      ('listrik juli 20 ribu', 20000, 'listrik juli'),
    ]) {
      final r = parseQuickEntry(line, today: today);
      expect((r.amountMinor, r.note), (amount, note), reason: line);
    }
    final gym = _parse('gym 24/7 50 wise');
    expect((gym.amountMinor, gym.note), (5000, 'gym 24/7'));
    final lunch = _parse('lunch 12:30 15 wise');
    expect((lunch.amountMinor, lunch.note), (1500, 'lunch 12:30'));
  });

  test('the day it was, however it is said', () {
    for (final (line, days) in [
      ('kopi 25rb kemarin lusa', 2),
      ('kopi 25rb 3 hari lalu', 3),
      ('kopi 25rb 3 hari yang lalu', 3),
      ('coffee 25k 2 days ago', 2),
      ('coffee 25k a week ago', 7),
      ('kopi 25rb seminggu lalu', 7),
      ('kopi 25rb tadi malam', 1),
      ('kopi 25rb tanggal 28', 3),
      ('kopi 25rb tgl 28 Des', 3),
      ('kopi 25rb 28 desember 2026', 3),
      ('coffee 25k dec 28', 3),
      ('coffee 25k on the 28th', 3),
      ('kopi 25rb tanggal 28/12', 3),
      ('kopi 25rb hari senin', 3),
      ('coffee 25k on monday', 3),
      ('kopi 25rb hari minggu', 4),
      ('kopi 25rb senin lalu', 3),
      ('kopi 25rb kamis lalu', 7),
      ('coffee 25k last thursday', 7),
      ('kopi 25rb tanggal 28/12/2025', 368),
      ('kopi 25rb tanggal 30 november', 31),
    ]) {
      final r = parseQuickEntry(line, today: today);
      expect(
        (r.daysAgo, r.amountMinor, r.note),
        (days, 25000, line.split(' ').first),
        reason: line,
      );
    }
    // A day still to come is one of the month or year before.
    final early = DateTime(2027, 1, 3);
    expect(parseQuickEntry('kopi tgl 28', today: early).daysAgo, 6);
    expect(parseQuickEntry('kopi 28 des', today: early).daysAgo, 6);
    // No such day.
    expect(parseQuickEntry('kopi 31 feb', today: today).daysAgo, isNull);
  });

  test('both languages in one line, with the words that lead up to a name', () {
    for (final line in [
      'oh Grab 25.000 kali 4 lewat GoPay habis itu masuk ke transport kemarin',
      'grab 25k x 4 pakai go pay budget ongkos yesterday',
      'yesterday Grab 25 ribu times 4 from gopay, category Transport',
    ]) {
      final r = parseQuickEntry(
        line,
        accounts: _accounts,
        budgets: _budgets,
        categories: _categories,
        today: today,
      );
      expect(
        (r.amountMinor, r.account, r.daysAgo, r.note.toLowerCase()),
        (100000, 3, 1, 'grab'),
        reason: line,
      );
      expect((r.budget ?? r.category), isNotNull, reason: line);
    }
  });

  test('candidates of one group are no doubt: the first of them', () {
    const pockets = [
      QuickCandidate(['BCA', 'Harian'], group: 'w2'),
      QuickCandidate(['BCA', 'Belanja'], group: 'w2'),
    ];
    expect(parseQuickEntry('kopi bca', accounts: pockets).account, 0);
    expect(parseQuickEntry('kopi bca belanja', accounts: pockets).account, 1);
  });

  test('what was understood is marked in the line', () {
    const line = 'kopi 25rb x 4 pakai GoPay kemarin';
    final r = parseQuickEntry(line, accounts: _accounts, today: today);
    expect(
      [for (final (from, to) in r.marks) line.substring(from, to)],
      ['25rb x 4', 'GoPay kemarin'],
    );
  });

  test('money that comes in is heard', () {
    for (final line in [
      'gaji 5jt',
      'salary 5m masuk bca',
      'dapat cashback 10rb',
      'got paid 2jt',
      'terima transferan 50rb',
    ]) {
      expect(soundsLikeIncome(line), isTrue, reason: line);
    }
    for (final line in [
      'kopi 25rb',
      'grab 25rb masuk ke transport',
      'bayar gaji pembantu 1jt',
      'kopi 25rb dapat promo',
    ]) {
      expect(soundsLikeIncome(line), isFalse, reason: line);
    }
  });

  test('a shop or a thing says its category', () {
    for (final (line, code) in [
      ('grab 25rb', 'transport.ride_hailing'),
      ('grabfood 25rb', 'food_drinks.delivery'),
      ('grab food 25rb', 'food_drinks.delivery'),
      ('isi bensin 50rb', 'transport.fuel'),
      ('kopi susu 25rb', 'food_drinks.coffee_snacks'),
      ('lunch 45k', 'food_drinks.eating_out'),
      ('indomaret 45k', 'groceries'),
      ('beli token listrik', 'bills_utilities.electricity'),
      ('netflix 54rb', 'subscriptions.video'),
      ('entah apa', null),
    ]) {
      expect(guessCategory(line), code, reason: line);
    }
    // Every code is one the app has.
    for (final code in guessableCategories) {
      expect(
        expenseCategories.containsKey(code) ||
            partsOfCategory(code).contains(code),
        isTrue,
        reason: code,
      );
    }
  });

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
