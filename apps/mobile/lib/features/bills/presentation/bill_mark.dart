import 'package:flutter/material.dart';

import '../../../core/design/svg_path.dart';
import '../../../core/design/tokens.dart';
import '../domain/bill.dart';
import 'bill_icon.dart';

/// A bill on a day: due, or paid on it.
typedef DayMark = ({Bill bill, DateTime on, bool paid});

/// A bill in small: the mark of its service, the icon of the thing, or its
/// letter (ADR-0052).
class BillMark extends StatelessWidget {
  const BillMark({
    super.key,
    required this.name,
    required this.color,
    this.size = 40,
    this.faded = false,
  });

  final String name;

  /// Under an icon or a letter; a service brings its own.
  final Color color;
  final double size;

  /// Paid or paused: the colour steps back, what is drawn stays readable.
  final bool faded;

  @override
  Widget build(BuildContext context) {
    final brand = brandOf(name);
    final fill = brand == null ? color : Color(brand.tile);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill.withValues(alpha: faded ? 0.36 : 1),
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        child: BillGlyph(
          name: name,
          size: size * 0.58,
          color: faded
              ? Theme.of(context).colorScheme.onSurface
              : brand == null
              ? Palet.putih
              : Color(brand.ink),
        ),
      ),
    );
  }
}

/// The same without the tile, in one colour.
class BillGlyph extends StatelessWidget {
  const BillGlyph({
    super.key,
    required this.name,
    required this.size,
    required this.color,
  });

  final String name;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (brandOf(name) case final brand?) {
      return CustomPaint(
        size: Size.square(size),
        painter: _Mark(brand.path, color),
      );
    }
    if (thingOf(name) case final icon?) {
      return Icon(icon, size: size, color: color);
    }
    return Text(
      name.characters.take(1).toString().toUpperCase(),
      textScaler: TextScaler.noScaling,
      style: Theme.of(context).textTheme.titleMedium!.copyWith(
        color: color,
        fontSize: size * 0.72,
        height: 1,
      ),
    );
  }
}

class _Mark extends CustomPainter {
  const _Mark(this.path, this.color);

  final String path;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..scale(size.width / 24)
    ..drawPath(svgPath(path), Paint()..color = color);

  @override
  bool shouldRepaint(_Mark old) => old.path != path || old.color != color;
}
