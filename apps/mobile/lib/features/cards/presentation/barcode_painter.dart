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

/// The code of [card], black on the white panel in both themes: a scanner
/// reads dark bars on a light ground.
class BarcodeView extends StatelessWidget {
  const BarcodeView({super.key, required this.card, this.height = 120});

  final MemberCard card;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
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
