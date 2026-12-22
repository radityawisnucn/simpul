import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/cards/domain/barcode.dart';
import 'package:simpul/features/cards/presentation/barcode_painter.dart';

void main() {
  test('the module size is a whole number of pixels for versions 1 to 5', () {
    for (var version = 1; version <= 5; version++) {
      final n = version * 4 + 17;
      final unit = QrPainter.moduleSize(BarcodeView.qrSide, n);
      expect(unit, unit.floorToDouble(), reason: 'version $version');
      expect(unit * (n + 8), lessThanOrEqualTo(BarcodeView.qrSide));
      expect(unit, greaterThanOrEqualTo(4));
    }
  });

  testWidgets('the matrix is drawn in whole modules inside its quiet zone', (
    tester,
  ) async {
    final matrix = qrMatrix('A');
    final n = matrix.length;
    final unit = QrPainter.moduleSize(BarcodeView.qrSide, n);
    final offset = ((BarcodeView.qrSide - unit * (n + 8)) / 2).floorToDouble();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox.square(
            dimension: BarcodeView.qrSide,
            child: CustomPaint(painter: QrPainter(matrix, Colors.black)),
          ),
        ),
      ),
    );
    // The first row starts with the 7-module finder pattern.
    expect(
      find.byType(CustomPaint).last,
      paints..rect(
        rect: Rect.fromLTWH(
          offset + 4 * unit,
          offset + 4 * unit,
          7 * unit,
          unit,
        ),
      ),
    );
  });
}
