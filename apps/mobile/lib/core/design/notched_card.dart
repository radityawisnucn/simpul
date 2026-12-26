import 'package:flutter/material.dart';

/// A rounded card whose top or bottom edge steps in or out in the middle, as
/// where a pocket of a wallet is cut. [top] and [bottom] are how deep the step
/// goes in; a negative [top] raises a tab instead, a negative [bottom] hangs one
/// below the box. [share] is how much of the width the steps take, the bottom
/// one [bottomShare] when given.
Path notchedPath(
  Size size, {
  double radius = 28,
  double top = 0,
  double bottom = 0,
  double share = 0.36,
  double? bottomShare,
}) {
  final (w, h) = (size.width, size.height);
  final y0 = top < 0 ? -top : 0.0;
  final r = Radius.circular(radius);
  final half = w * share / 2;
  final cx = w / 2;

  /// From the straight edge at [x], over [slope], to [y].
  void step(Path p, double x, double fromY, double dx, double toY) =>
      p.cubicTo(x + dx / 2, fromY, x + dx / 2, toY, x + dx, toY);

  final p = Path()..moveTo(radius, y0);
  if (top != 0) {
    final slope = top.abs() + 8;
    p.lineTo(cx - half - slope, y0);
    step(p, cx - half - slope, y0, slope, y0 + top);
    p.lineTo(cx + half, y0 + top);
    step(p, cx + half, y0 + top, slope, y0);
  }
  p
    ..lineTo(w - radius, y0)
    ..arcToPoint(Offset(w, y0 + radius), radius: r)
    ..lineTo(w, h - radius)
    ..arcToPoint(Offset(w - radius, h), radius: r);
  if (bottom != 0) {
    final slope = bottom.abs() + 8;
    final half = w * (bottomShare ?? share) / 2;
    p.lineTo(cx + half + slope, h);
    step(p, cx + half + slope, h, -slope, h - bottom);
    p.lineTo(cx - half, h - bottom);
    step(p, cx - half, h - bottom, -slope, h);
  }
  return p
    ..lineTo(radius, h)
    ..arcToPoint(Offset(0, h - radius), radius: r)
    ..lineTo(0, y0 + radius)
    ..arcToPoint(Offset(radius, y0), radius: r)
    ..close();
}

class _NotchClipper extends CustomClipper<Path> {
  const _NotchClipper(this.radius, this.top, this.bottom, this.share);

  final double radius;
  final double top;
  final double bottom;
  final double share;

  @override
  Path getClip(Size size) =>
      notchedPath(size, radius: radius, top: top, bottom: bottom, share: share);

  @override
  bool shouldReclip(_NotchClipper old) =>
      old.radius != radius ||
      old.top != top ||
      old.bottom != bottom ||
      old.share != share;
}

class NotchedCard extends StatelessWidget {
  const NotchedCard({
    super.key,
    required this.color,
    required this.child,
    this.radius = 28,
    this.top = 0,
    this.bottom = 0,
    this.share = 0.36,
  });

  final Color color;
  final Widget child;
  final double radius;
  final double top;
  final double bottom;

  /// How much of the width the step takes.
  final double share;

  @override
  Widget build(BuildContext context) => ClipPath(
    clipper: _NotchClipper(radius, top, bottom, share),
    child: Material(color: color, child: child),
  );
}

/// A dashed outline with round corners, or one dashed line when it has no
/// height.
class DashedPainter extends CustomPainter {
  const DashedPainter(
    this.color, {
    this.radius = 18,
    this.width = 1.5,
    this.top = 0,
    this.share = 0.2,
  });

  final Color color;
  final double radius;
  final double width;

  /// How deep the top edge steps in, as in [notchedPath].
  final double top;
  final double share;

  @override
  void paint(Canvas canvas, Size size) {
    final path = size.height == 0
        ? (Path()..lineTo(size.width, 0))
        : top != 0
        ? notchedPath(size, radius: radius, top: top, share: share)
        : (Path()..addRRect(
            RRect.fromRectAndRadius(
              (Offset.zero & size).deflate(1),
              Radius.circular(radius),
            ),
          ));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (final metric in path.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += 13) {
        canvas.drawPath(metric.extractPath(start, start + 7), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DashedPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.width != width ||
      old.top != top ||
      old.share != share;
}
