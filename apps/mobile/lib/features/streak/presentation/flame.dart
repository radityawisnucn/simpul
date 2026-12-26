import 'package:flutter/material.dart';

import '../../../core/design/svg_path.dart';
import '../../../core/design/tokens.dart';
import '../domain/streak.dart';

/// On what is light in light mode and dark in dark mode; the blue and the two
/// purples are the exception to "one purple" (ADR-0055).
Color flameColor(StreakLevel level, Brightness mode) => switch ((level, mode)) {
  (StreakLevel.spark, Brightness.light) => Palet.dataLangit,
  (StreakLevel.spark, Brightness.dark) => WarnaDark.tileLangit,
  (StreakLevel.flame, Brightness.light) => Palet.amethyst300,
  (StreakLevel.flame, Brightness.dark) => Palet.amethyst200,
  (_, Brightness.light) => Palet.amethyst600,
  (_, Brightness.dark) => Palet.amethyst400,
};

/// The flame of a [level], larger from one level to the next inside a box of
/// one [size]. Not [lit]: its outline, in the text colour.
class Flame extends StatelessWidget {
  const Flame({
    super.key,
    required this.level,
    required this.size,
    this.lit = true,
    this.on,
  });

  /// Null draws the first one.
  final StreakLevel? level;
  final double size;
  final bool lit;

  /// How light the ground is; null follows the theme.
  final Brightness? on;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = level ?? StreakLevel.spark;
    return CustomPaint(
      size: Size.square(size),
      painter: _FlamePainter(
        l,
        lit ? flameColor(l, on ?? theme.brightness) : null,
        theme.colorScheme.onSurface,
      ),
    );
  }
}

class _FlamePainter extends CustomPainter {
  const _FlamePainter(this.level, this.color, this.line);

  final StreakLevel level;

  /// Null: only the outline, in [line].
  final Color? color;
  final Color line;

  static const _one =
      'M13.2 1.5C13.6 6.4 19.5 8.9 19.5 15C19.5 19.3 16.2 22.5 12 22.5C7.8 22.5 '
      '4.5 19.3 4.5 15C4.5 12.1 5.9 9.9 7.6 8.2C7.7 9.9 8.3 11 9.4 11.6C9 7.9 '
      '10.2 4.2 13.2 1.5Z';
  static const _two =
      'M12.4 0.8C12.8 4.6 15.4 6.3 16.8 8.9C17.3 7.9 17.5 6.9 17.3 5.6C19.7 8.1 '
      '21 11.3 21 14.4C21 19.4 17.1 23.2 12 23.2C6.9 23.2 3 19.4 3 14.4C3 11.3 '
      '4.4 8.9 6.4 6.9C6.5 8.9 7.1 10.3 8.3 11C7.9 7 9.2 3.3 12.4 0.8Z';
  static const _core =
      'M12 12C13.2 14.4 15.8 15.4 15.8 18C15.8 20.2 14.1 21.6 12 21.6C9.9 21.6 '
      '8.2 20.2 8.2 18C8.2 15.4 10.8 14.4 12 12Z';

  @override
  void paint(Canvas canvas, Size size) {
    final (body, scale) = switch (level) {
      StreakLevel.spark => (_one, 0.76),
      StreakLevel.flame => (_two, 0.88),
      StreakLevel.blaze || StreakLevel.star => (_two, 1.0),
    };
    // Every flame stands on the same ground.
    canvas
      ..translate(size.width / 2, size.height)
      ..scale(size.width / 24 * scale)
      ..translate(-12, -24);
    final fill = color;
    if (fill == null) {
      canvas.drawPath(
        svgPath(body),
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 2 / scale,
      );
      return;
    }
    canvas
      ..drawPath(svgPath(body), Paint()..color = fill)
      ..drawPath(
        svgPath(_core),
        Paint()
          ..color = level == StreakLevel.star
              ? Palet.amethyst100
              : Palet.putih.withValues(alpha: 0.38),
      );
  }

  @override
  bool shouldRepaint(_FlamePainter old) =>
      old.level != level || old.color != color || old.line != line;
}
