import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/design/knot_art.dart';
import '../../../core/design/svg_path.dart';
import '../../../core/design/tokens.dart';
import '../domain/streak.dart';
import 'flame.dart';
import 'knot_flame.dart';

/// 0 before [from], 1 after [to] on a 0..1 clock, eased by [curve].
double span(
  double t,
  double from,
  double to, [
  Curve curve = Curves.easeOutCubic,
]) => curve.transform(((t - from) / (to - from)).clamp(0.0, 1.0));

/// What burns on the streak page (ADR-0058).
class StreakFire {
  const StreakFire({
    required this.heat,
    required this.fire,
    required this.rise,
    required this.was,
    required this.now,
  });

  /// 0 the logo, 1 the flame.
  final Animation<double> heat;
  final FireClock fire;

  /// 0 to 1 while the flame goes from [was] to [now]; the burst is at
  /// [burst], where the sound has it. Null [was] is the logo.
  final Animation<double> rise;
  final StreakLevel? was;
  final StreakLevel? now;

  static const burst = 0.3;
}

/// A bead runs down a thread, the thread ties itself into the Simpul knot, the
/// colour floods the page from it and the knot catches [burning]. [t] is the
/// page's opening clock.
class StreakArt extends CustomPainter {
  StreakArt(
    this.t, {
    required this.from,
    required Color this.to,
    required ScrollController this.scroll,
    required StreakFire this.burning,
  }) : fromMiddle = null,
       super(
         repaint: Listenable.merge([
           t,
           scroll,
           burning.heat,
           burning.fire,
           burning.rise,
         ]),
       );

  /// The splash: no flood, and the knot sits [fromMiddle] of the page.
  StreakArt.plain(this.t, {required this.from, required double this.fromMiddle})
    : to = null,
      scroll = null,
      burning = null,
      super(repaint: t);

  final Animation<double> t;
  final Color from;

  /// Where the flood ends; null leaves the page as it is.
  final Color? to;
  final double? fromMiddle;

  /// Null on the splash, whose knot stays a knot.
  final StreakFire? burning;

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
    if (burning case final b? when tie == 1 && b.now != null) {
      if (_flame(canvas, mid, b)) return;
    }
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

  /// The knot as it burns; false while it is still the logo.
  bool _flame(Canvas canvas, Offset mid, StreakFire b) {
    final r = b.rise.value;
    final rising = r > 0 && r < 1;
    // One moment for the shape, the colour, the ring and the sound.
    final turned = span(r, StreakFire.burst, StreakFire.burst + 0.14);
    final heat = r > 0 && b.was == null ? turned : b.heat.value;
    if (heat == 0 && !rising) return false;
    final now = b.now!, was = b.was ?? now;
    double between(double a, double z) => a + (z - a) * turned;
    final color = Color.lerp(
      flameColor(was, Brightness.dark),
      flameColor(now, Brightness.dark),
      turned,
    )!;

    // Three pulls on the thread, then it lets go.
    var size = 1.35 + (1.12 - 1.35) * heat;
    var shiver = 0.0;
    if (rising && r < StreakFire.burst) {
      final x = r / StreakFire.burst;
      size *= 1 - 0.14 * Curves.easeInOut.transform(x);
      shiver = 3 * math.sin(x * 3 * 2 * math.pi * 3) * (1 - (x * 3) % 1);
    } else if (rising) {
      final x = (r - StreakFire.burst) / (1 - StreakFire.burst);
      size *= 1 + 0.26 * math.sin(math.pi * math.min(1, x * 1.6)) * (1 - x);
    }
    // A touch makes it jump a little.
    size *= 1 + 0.06 * math.sin(math.pi * math.min(1, b.fire.value / 0.09));

    final foot = mid + const Offset(0, 38 * 1.35);
    final heart = foot - const Offset(0, 56);
    if (rising && r > StreakFire.burst) {
      _burst(
        canvas,
        heart,
        color,
        (r - StreakFire.burst) / (1 - StreakFire.burst),
      );
    }
    final path = KnotFlame.path(
      heat: heat,
      grown: between(flameGrown(was), flameGrown(now)),
      t: b.fire.phase,
      life: b.fire.life,
    );
    canvas
      ..save()
      ..translate(foot.dx + shiver, foot.dy)
      ..scale(size)
      ..drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Color.lerp(color, Palet.putih, 0.35)!.withValues(alpha: heat),
              color.withValues(alpha: heat),
            ],
          ).createShader(const Rect.fromLTRB(-50, -126, 50, 0)),
      );
    if (now == StreakLevel.star && turned == 1 || was == StreakLevel.star) {
      canvas.drawPath(
        KnotFlame.heart,
        Paint()..color = Palet.putih.withValues(alpha: heat),
      );
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = Palet.putih
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9 - 2.5 * heat
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
    return true;
  }

  /// A ring that runs outwards and embers that rise and go out.
  void _burst(Canvas canvas, Offset from, Color color, double x) {
    final out = Curves.easeOutCubic.transform(x);
    canvas.drawCircle(
      from,
      50 + 190 * out,
      Paint()
        ..color = Palet.putih.withValues(alpha: 0.5 * (1 - out))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 * (1 - out) + 0.5,
    );
    const count = 18;
    for (var i = 0; i < count; i++) {
      // Not evenly, and the same each time.
      final a = i * 2 * math.pi / count + 0.4 * math.sin(i * 2.3);
      final far = 58 + (70 + 60 * math.sin(i * 1.7).abs()) * out;
      canvas.drawCircle(
        from + Offset(math.cos(a) * far, math.sin(a) * far - 46 * x * x),
        (2.4 + 2.2 * math.cos(i * 3.1).abs()) * (1 - x),
        Paint()..color = i.isEven ? Palet.putih : color,
      );
    }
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
  bool shouldRepaint(StreakArt old) =>
      old.from != from || old.to != to || old.burning != burning;
}

/// The ring and the sparks a flame throws out as it lands.
class FlameBurst extends CustomPainter {
  const FlameBurst(this.t, this.color);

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
  bool shouldRepaint(FlameBurst old) => old.t != t || old.color != color;
}
