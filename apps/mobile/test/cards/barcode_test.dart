import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/cards/domain/barcode.dart';
import 'package:simpul/features/cards/domain/member_card.dart';

import 'qr_fixtures.dart';

String _bits(List<bool> modules) => modules.map((m) => m ? '1' : '0').join();

/// Bar and space widths as modules, bar first.
String _runs(String widths) {
  final out = StringBuffer();
  for (final (i, w) in widths.split('').indexed) {
    out.write((i.isEven ? '1' : '0') * int.parse(w));
  }
  return out.toString();
}

void main() {
  group('Code128 subset B', () {
    test('! is start B, value 1, its check symbol and stop', () {
      expect(
        _bits(barModules('!', CodeFormat.code128)),
        '11010010000' // start B
        '11001101100' // ! = value 1
        '11001100110' // check: (104 + 1 * 1) % 103 = 2
        '1100011101011', // stop
      );
    });

    test('A1 has start, two symbols, check and stop', () {
      final modules = barModules('A1', CodeFormat.code128);
      expect(modules.length, 11 * (1 + 2 + 1) + 13);
      // A = 33, 1 = 17; check = (104 + 33 + 2 * 17) % 103 = 68.
      expect(
        _bits(modules),
        '${_runs('211214')}${_runs('111323')}${_runs('123221')}'
        '${_runs(code128Widths[68])}${_runs(code128Widths[106])}',
      );
    });

    test('every pattern spans 11 modules, the stop 13, none repeats', () {
      for (var v = 0; v < 106; v++) {
        final w = code128Widths[v].split('').map(int.parse).toList();
        expect(w.reduce((a, b) => a + b), 11, reason: 'value $v');
        // Bars of a Code128 symbol add up to an even number of modules.
        expect((w[0] + w[2] + w[4]) % 2, 0, reason: 'value $v');
      }
      expect(
        code128Widths[106].split('').map(int.parse).reduce((a, b) => a + b),
        13,
      );
      expect(code128Widths.toSet().length, code128Widths.length);
    });

    test('starts with a bar and ends with one', () {
      final modules = barModules('Simpul 123', CodeFormat.code128);
      expect(modules.first, isTrue);
      expect(modules.last, isTrue);
    });
  });

  group('EAN13', () {
    test('has 95 modules with guards in the right place', () {
      final bits = _bits(barModules('4006381333931', CodeFormat.ean13));
      expect(bits.length, 95);
      expect(bits.substring(0, 3), '101');
      expect(bits.substring(45, 50), '01010');
      expect(bits.substring(92), '101');
    });

    test('4006381333931 uses parity LGLLGG on the left and R codes right', () {
      final bits = _bits(barModules('4006381333931', CodeFormat.ean13));
      const left = [
        '0001101', // 0 in L
        '0100111', // 0 in G
        '0101111', // 6 in L
        '0111101', // 3 in L
        '0001001', // 8 in G
        '0110011', // 1 in G
      ];
      const right = [
        '1000010', // 3
        '1000010', // 3
        '1000010', // 3
        '1110100', // 9
        '1000010', // 3
        '1100110', // 1 (check digit)
      ];
      expect(bits.substring(3, 45), left.join());
      expect(bits.substring(50, 92), right.join());
    });

    test('twelve digits are refused: BR-40 wants all thirteen', () {
      expect(
        () => barModules('400638133393', CodeFormat.ean13),
        throwsArgumentError,
      );
    });

    test('rejects a wrong check digit and non-digits', () {
      expect(
        () => barModules('4006381333932', CodeFormat.ean13),
        throwsArgumentError,
      );
      expect(
        () => barModules('40063813339', CodeFormat.ean13),
        throwsArgumentError,
      );
    });
  });

  group('Code39', () {
    test('AB is *A*B* with a narrow gap between characters', () {
      final modules = barModules('AB', CodeFormat.code39);
      // 4 characters of 6 narrow + 3 wide modules, 3 gaps.
      expect(modules.length, 4 * 15 + 3);
      final bits = _bits(modules);
      expect(bits.substring(0, 15), _runs('131131311')); // *
      expect(bits[15], '0');
      expect(bits.substring(16, 31), _runs('311113113')); // A
      expect(bits[31], '0');
      expect(bits.substring(32, 47), _runs('113113113')); // B
      expect(bits[47], '0');
      expect(bits.substring(48), _runs('131131311')); // *
    });

    test('every character has three wide elements', () {
      for (final c in code39Patterns.entries) {
        expect('w'.allMatches(c.value).length, 3, reason: c.key);
        expect(c.value.length, 9, reason: c.key);
      }
      expect(code39Patterns.values.toSet().length, code39Patterns.length);
      expect(code39Patterns.length, 44);
    });

    test('rejects a lower-case letter', () {
      expect(() => barModules('ab', CodeFormat.code39), throwsArgumentError);
    });
  });

  group('QR', () {
    String rows(List<List<bool>> m) =>
        m.map((r) => r.map((d) => d ? '1' : '0').join()).join('\n');

    for (final MapEntry(key: name, value: (value, version, expected))
        in qrFixtures.entries) {
      test('$name matches the matrix of an independent encoder', () {
        final m = qrMatrix(value);
        expect(m.length, version * 4 + 17);
        expect(rows(m), expected.join('\n'));
      });
    }

    test('has finder patterns in three corners and none bottom right', () {
      final m = qrMatrix('A');
      const finder = [
        '1111111',
        '1000001',
        '1011101',
        '1011101',
        '1011101',
        '1000001',
        '1111111',
      ];
      String at(int r, int c) => [
        for (var i = 0; i < 7; i++) m[r + i].sublist(c, c + 7),
      ].map((r) => r.map((d) => d ? '1' : '0').join()).join(',');
      final want = finder.join(',');
      final n = m.length;
      expect(at(0, 0), want);
      expect(at(0, n - 7), want);
      expect(at(n - 7, 0), want);
      expect(at(n - 7, n - 7), isNot(want));
    });

    test('is deterministic', () {
      expect(qrMatrix('MEMBER-77'), qrMatrix('MEMBER-77'));
    });

    test('rejects what the card form rejects', () {
      expect(() => qrMatrix('café'), throwsArgumentError);
      expect(() => qrMatrix('x' * 65), throwsArgumentError);
      expect(() => qrMatrix('  '), throwsArgumentError);
    });

    test('64 characters need version 5 or less at level M', () {
      expect(qrMatrix('~' * 64).length, lessThanOrEqualTo(5 * 4 + 17));
    });
  });
}
