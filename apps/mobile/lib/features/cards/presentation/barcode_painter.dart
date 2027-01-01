import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../domain/barcode.dart';
import '../domain/member_card.dart';

/// Draws [modules] as bars across the full width; the caller leaves the quiet
/// zone around it.
class BarcodePainter extends CustomPainter {
  const BarcodePainter(this.modules, this.color);

  final List<bool> modules;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / modules.length;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    var i = 0;
    while (i < modules.length) {
      if (!modules[i]) {
        i++;
        continue;
      }
      final start = i;
      while (i < modules.length && modules[i]) {
        i++;
      }
      canvas.drawRect(
        Rect.fromLTWH(start * unit, 0, (i - start) * unit, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(BarcodePainter old) =>
      old.color != color || old.modules != modules;
}

/// Draws a QR [matrix] with a four-module quiet zone of its own. Modules are a
/// whole number of pixels so a scanner sees them uniform, and the code is
/// centred in the square it is given.
class QrPainter extends CustomPainter {
  const QrPainter(this.matrix, this.color);

  final List<List<bool>> matrix;
  final Color color;

  static const quietZone = 4;

  /// Pixels per module for a code of [modules] across in a square of [side].
  static double moduleSize(double side, int modules) =>
      (side / (modules + 2 * quietZone)).floorToDouble();

  @override
  void paint(Canvas canvas, Size size) {
    final unit = moduleSize(size.width, matrix.length);
    final offset = ((size.width - unit * (matrix.length + 2 * quietZone)) / 2)
        .floorToDouble();
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (final (r, row) in matrix.indexed) {
      var c = 0;
      while (c < row.length) {
        if (!row[c]) {
          c++;
          continue;
        }
        final start = c;
        while (c < row.length && row[c]) {
          c++;
        }
        canvas.drawRect(
          Rect.fromLTWH(
            offset + (start + quietZone) * unit,
            offset + (r + quietZone) * unit,
            (c - start) * unit,
            unit,
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(QrPainter old) =>
      old.color != color || old.matrix != matrix;
}

/// The code of [card], black on the white panel in both themes: a scanner
/// reads dark bars on a light ground.
class BarcodeView extends StatelessWidget {
  const BarcodeView({
    super.key,
    required this.card,
    this.height = 120,
    this.side = qrSide,
  });

  final MemberCard card;
  final double height;

  /// Of a QR code.
  final double side;

  /// Side of a QR code with its quiet zone, in logical pixels.
  static const qrSide = 220.0;

  @override
  Widget build(BuildContext context) => card.format == CodeFormat.qr
      ? Center(
          child: SizedBox.square(
            dimension: side,
            child: CustomPaint(
              painter: QrPainter(qrMatrix(card.number), Palet.tinta),
            ),
          ),
        )
      : SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: BarcodePainter(
              barModules(card.number, card.format),
              Palet.tinta,
            ),
          ),
        );
}
