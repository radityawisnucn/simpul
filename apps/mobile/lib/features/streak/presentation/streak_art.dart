import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/design/knot_art.dart';
import '../../../core/design/svg_path.dart';
import '../../../core/design/tokens.dart';

/// 0 before [from], 1 after [to] on a 0..1 clock, eased by [curve].
double span(
  double t,
  double from,
  double to, [
  Curve curve = Curves.easeOutCubic,
]) => curve.transform(((t - from) / (to - from)).clamp(0.0, 1.0));

/// A bead runs down a thread, the thread ties itself into the Simpul knot and
/// the colour floods the page from it. [t] is the page's opening clock.
class StreakArt extends CustomPainter {
  StreakArt(
    this.t, {
    required this.from,
    required Color this.to,
    required ScrollController this.scroll,
  }) : fromMiddle = null,
       super(repaint: Listenable.merge([t, scroll]));

  /// The splash: no flood, and the knot sits [fromMiddle] of the page.
  StreakArt.plain(this.t, {required this.from, required double this.fromMiddle})
    : to = null,
      scroll = null,
      super(repaint: t);

  final Animation<double> t;
  final Color from;

  /// Where the flood ends; null leaves the page as it is.
  final Color? to;
  final double? fromMiddle;

  /// The knot leaves with the content, or the words would run over it.
  final ScrollController? scroll;

  /// Where the knot sits, from the top of the page.
  static const centre = 168.0;
  static final Path _knot = svgPath(
    KnotPaths.knot.$2,
  ).shift(const Offset(-41, -38));

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    final scrolled = scroll?.hasClients ?? false ? scroll!.offset : 0.0;
    final mid = Offset(
      size.width / 2,
      fromMiddle == null ? centre - scrolled : size.height / 2 + fromMiddle!,
    );
    final reach = size.longestSide * 1.2;

    final to = this.to;
    final flood = to == null ? 0.0 : span(v, 0.3, 0.52, Curves.easeInOutCubic);
    if (to != null && flood > 0) {
      canvas.save();
      if (flood < 1) {
        canvas.clipPath(
          Path()..addOval(Rect.fromCircle(center: mid, radius: reach * flood)),
        );
      }
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [from, to],
          ).createShader(Offset.zero & size),
      );
      _rays(canvas, mid, reach, v);
      canvas.restore();
    }

    // The thread and its bead, before the knot is tied.
    final fall = span(v, 0, 0.2, Curves.easeInCubic);
    final gone = 1 - span(v, 0.24, 0.34);
    if (gone > 0) {
      final start = Offset(mid.dx + 150, -20);
      canvas.drawLine(
        start,
        Offset.lerp(start, mid, 1)!,
        Paint()
          ..color = from.withValues(alpha: 0.35 * gone)
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        Offset.lerp(start, mid, fall)!,
        9 * gone,
        Paint()..color = from,
      );
    }

    final tie = span(v, 0.18, 0.42, Curves.easeInOut);
    if (tie == 0) return;
    // A little past its size and back, once.
    final grow = 1.35 * (0.6 + 0.4 * span(v, 0.3, 0.55, Curves.easeOutBack));
    canvas
      ..save()
      ..translate(mid.dx, mid.dy)
      ..scale(grow);
    final ink = to == null
        ? from
        : Color.lerp(from, Palet.putih, span(v, 0.3, 0.36))!;
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final m in _knot.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * tie), line);
    }
    canvas.restore();
  }

  void _rays(Canvas canvas, Offset mid, double reach, double v) {
    const count = 12;
    // Slows to a stop: nothing moves once the page is read.
    final turn = 0.5 * span(v, 0.3, 1);
    final show = span(v, 0.45, 0.65);
    final ray = Paint()..color = Palet.putih.withValues(alpha: 0.05 * show);
    const half = math.pi / count / 2;
    for (var i = 0; i < count; i++) {
      final a = turn + i * 2 * math.pi / count;
      canvas.drawPath(
        Path()
          ..moveTo(mid.dx, mid.dy)
          ..lineTo(
            mid.dx + reach * math.cos(a - half),
            mid.dy + reach * math.sin(a - half),
          )
          ..lineTo(
            mid.dx + reach * math.cos(a + half),
            mid.dy + reach * math.sin(a + half),
          )
          ..close(),
        ray,
      );
    }
  }

  @override
  bool shouldRepaint(StreakArt old) => old.from != from || old.to != to;
}

/// The ring and the sparks a check throws out as it lands.
class CheckBurst extends CustomPainter {
  const CheckBurst(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final mid = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final paint = Paint()..color = color.withValues(alpha: 1 - t);
    canvas.drawCircle(
      mid,
      r * (1 + 0.7 * t),
      Paint()
        ..color = paint.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + 0.3;
      canvas.drawCircle(
        mid + Offset(math.cos(a), math.sin(a)) * r * (1 + 0.9 * t),
        2.2 * (1 - t),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CheckBurst old) => old.t != t || old.color != color;
}
