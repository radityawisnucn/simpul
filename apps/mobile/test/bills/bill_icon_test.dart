import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/svg_path.dart';
import 'package:simpul/core/design/tokens.dart';
import 'package:simpul/features/bills/presentation/bill_icon.dart';
import 'package:simpul/features/bills/presentation/bill_mark.dart';
import 'package:simpul/features/bills/presentation/brand_marks.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

void main() {
  test('a known service is found by its name, in any case, among words', () {
    expect(brandOf('Netflix'), netflixMark);
    expect(brandOf('langganan SPOTIFY premium'), spotifyMark);
    expect(brandOf('Google One 100GB'), googleMark);
  });

  test('of two services the longer name wins', () {
    expect(brandOf('YouTube Premium'), youtubeMark);
    expect(brandOf('YouTube Music'), youtubeMusicMark);
    expect(brandOf('Google Play Pass'), googlePlayMark);
  });

  test('ordinary bills get the icon of the thing', () {
    for (final (name, icon) in [
      ('Kos bulanan', Icons.home_outlined),
      ('Rent', Icons.home_outlined),
      ('Listrik rumah', Icons.bolt),
      ('Sewa mobil', Icons.directions_car_outlined),
      ('Sewa rumah', Icons.home_outlined),
      ('Internet', Icons.wifi),
      ('IndiHome', Icons.wifi),
      ('Token listrik', Icons.bolt),
      ('PLN pascabayar', Icons.bolt),
      ('Pulsa dan paket data', Icons.smartphone),
      ('PDAM', Icons.water_drop_outlined),
      ('BPJS Kesehatan', Icons.health_and_safety_outlined),
      ('Asuransi mobil', Icons.health_and_safety_outlined),
      ('Disney+', Icons.smart_display_outlined),
      ('Gaji', Icons.payments_outlined),
    ]) {
      expect(brandOf(name), isNull, reason: name);
      expect(thingOf(name), icon, reason: name);
    }
  });

  test('part of a word is no match', () {
    for (final name in ['Kosmetik', 'Gasing', 'Applebee', 'Maxim', '', '***']) {
      expect(brandOf(name), isNull, reason: name);
      expect(thingOf(name), isNull, reason: name);
    }
  });

  test('banks and e-wallets get no mark', () {
    for (final name in ['BCA', 'GoPay', 'ShopeePay', 'Jago', 'Google Pay']) {
      expect(brandOf(name), isNull, reason: name);
    }
  });

  test('every mark draws within its grid', () {
    for (final mark in allBrands) {
      // Of the control points, which may lie a little outside.
      final box = svgPath(mark.path).getBounds();
      expect(box.longestSide, inInclusiveRange(20, 26));
      expect(box.left, greaterThanOrEqualTo(-1));
      expect(box.top, greaterThanOrEqualTo(-1));
      expect(box.right, lessThanOrEqualTo(25));
      expect(box.bottom, lessThanOrEqualTo(25));
    }
  });

  test('white words can be read on the colour of every service', () {
    for (final mark in allBrands) {
      expect(
        _contrast(deepened(Color(mark.color)), Palet.putih),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  testWidgets('the letter is what is left', (tester) async {
    Future<void> show(String name) => tester.pumpWidget(
      MaterialApp(
        home: BillMark(name: name, color: Palet.dataPlum),
      ),
    );
    await show('Arisan');
    expect(find.text('A'), findsOneWidget);
    await show('Kos');
    expect(find.text('K'), findsNothing);
    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    await show('Netflix');
    expect(find.text('N'), findsNothing);
    expect(find.byType(Icon), findsNothing);
    await show('');
    expect(tester.takeException(), isNull);
  });
}
