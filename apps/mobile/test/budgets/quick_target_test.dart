import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/budgets/domain/goal_parts.dart';
import 'package:simpul/features/budgets/domain/quick_target.dart';
import 'package:simpul/features/money_view/money_view.dart';

final _today = DateTime(2026, 12, 26);

QuickTarget _read(String line, {int exponent = 0}) =>
    parseQuickTarget(line, today: _today, exponent: exponent);

void main() {
  test('one goal, its amount and its month', () {
    final q = _read('mau nabung buat laptop baru 15 juta bulan Juni');
    expect(q.name, 'Laptop baru');
    expect(q.targetMinor, 15000000);
    expect(q.date, DateTime(2027, 6, 30));
    expect(q.parts, isEmpty);
  });

  test('as speech writes it, without punctuation', () {
    final q = _read(
      'liburan ke Bali tiket berangkat 1,5 juta tiket pulang 1,5 juta '
      'penginapan 3 juta dan jajan 500 ribu 6 bulan lagi',
    );
    expect(q.name, 'Liburan ke Bali');
    expect(q.parts, const [
      (name: 'Tiket berangkat', amountMinor: 1500000, paid: false),
      (name: 'Tiket pulang', amountMinor: 1500000, paid: false),
      (name: 'Penginapan', amountMinor: 3000000, paid: false),
      (name: 'Jajan', amountMinor: 500000, paid: false),
    ]);
    expect(q.targetMinor, 6500000);
    expect(q.date, DateTime(2027, 6, 26));
  });

  test('a colon ends the name of the goal', () {
    final q = _read('Nikah: katering 40 juta, gedung 25jt, Desember 2027');
    expect(q.name, 'Nikah');
    expect(q.parts.map((p) => p.name), ['Katering', 'Gedung']);
    expect(q.targetMinor, 65000000);
    expect(q.date, DateTime(2027, 12, 31));
  });

  test('a first amount that covers the rest is the target', () {
    final q = _read('Renovasi 10 juta, cat 2 juta, keramik 5 juta');
    expect(q.name, 'Renovasi');
    expect(q.targetMinor, 10000000);
    expect(q.parts, const [
      (name: 'Cat', amountMinor: 2000000, paid: false),
      (name: 'Keramik', amountMinor: 5000000, paid: false),
    ]);
  });

  test('the name can come after the amount', () {
    expect(_read('5 juta untuk kado ibu').name, 'Kado ibu');
    final q = _read('tiket 2 juta hotel 3 juta buat liburan ke Jepang');
    expect(q.name, 'Liburan ke Jepang');
    expect(q.parts, hasLength(2));
  });

  test('juta and ribu side by side are one amount', () {
    expect(_read('sepeda 2 juta 500 ribu').targetMinor, 2500000);
  });

  test('English, in dollars', () {
    final q = _read(
      r'I want to save for Japan trip flight 800 hotel 600 by May 2027',
      exponent: 2,
    );
    expect(q.name, 'Japan trip');
    expect(q.targetMinor, 140000);
    expect(q.date, DateTime(2027, 5, 31));
  });

  test('dates', () {
    expect(_read('a 1 juta 12 Maret').date, DateTime(2027, 3, 12));
    expect(_read('a 1 juta 28 Desember').date, DateTime(2026, 12, 28));
    expect(_read('a 1 juta tahun depan').date, DateTime(2027, 12, 31));
    expect(_read('a 1 juta bulan depan').date, DateTime(2027, 1, 31));
    expect(_read('a 1 juta 31 Februari 2028').date, DateTime(2028, 2, 29));
    // Behind us: left for the user to pick.
    expect(_read('a 1 juta Juni 2020').date, isNull);
    expect(_read('a 1 juta').date, isNull);
  });

  test('a small bare figure is not an amount in rupiah', () {
    final q = _read('Liburan 2027 buat 4 orang 8 juta');
    expect(q.name, 'Liburan 2027 buat 4 orang');
    expect(q.targetMinor, 8000000);
  });

  test('a part without an amount stays, to be filled in', () {
    final q = _read('Bali: tiket 2 juta, hotel');
    expect(q.parts.last, (name: 'Hotel', amountMinor: 0, paid: false));
  });

  test('nothing to read', () {
    final q = _read('  ');
    expect(q.name, '');
    expect(q.targetMinor, isNull);
    expect(_read('liburan').name, 'Liburan');
  });

  test('savings fill the parts in order', () {
    const parts = <GoalPart>[
      (name: 'a', amountMinor: 100, paid: false),
      (name: 'b', amountMinor: 200, paid: false),
      (name: 'c', amountMinor: 50, paid: false),
    ];
    expect(fillParts(0, parts), [0, 0, 0]);
    expect(fillParts(-5, parts), [0, 0, 0]);
    expect(fillParts(150, parts), [100, 50, 0]);
    expect(fillParts(999, parts), [100, 200, 50]);
    expect(partsTotal(parts), 350);

    // A paid part takes nothing from the savings.
    const paid = <GoalPart>[
      (name: 'a', amountMinor: 100, paid: true),
      (name: 'b', amountMinor: 200, paid: false),
    ];
    expect(fillParts(150, paid), [100, 150]);
    expect(coverOf(150, paid), 250);
  });
}
