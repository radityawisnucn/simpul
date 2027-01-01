import 'package:flutter/material.dart';

/// How far something is: a thread with a bead at its end (ADR-0083). What it
/// says is written next to it, so a screen reader skips it.
class ThreadBar extends StatelessWidget {
  const ThreadBar(
    this.value, {
    super.key,
    this.height = 10,
    this.color,
    this.track,
  });

  final double value;

  /// Of the bead; the thread is two fifths of it.
  final double height;
  final Color? color;
  final Color? track;

  double get shown => value.clamp(0, 1).toDouble();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.fromHeight(height),
        painter: _Thread(
          shown,
          color ?? colors.primary,
          track ?? colors.outlineVariant,
        ),
      ),
    );
  }
}

class _Thread extends CustomPainter {
  const _Thread(this.value, this.ink, this.track);

  final double value;
  final Color ink;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final bead = size.height / 2;
    final end = bead + (size.width - 2 * bead) * value;
    final line = Paint()
      ..strokeWidth = size.height * 0.4
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(
        Offset(bead, bead),
        Offset(size.width - bead, bead),
        line..color = track,
      )
      ..drawLine(Offset(bead, bead), Offset(end, bead), line..color = ink)
      ..drawCircle(Offset(end, bead), bead, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_Thread old) =>
      old.value != value || old.ink != ink || old.track != track;
}
