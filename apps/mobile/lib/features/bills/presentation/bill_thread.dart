import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../domain/bill.dart';

/// A bill on a day of the month: due, or paid on it.
typedef DayMark = ({Bill bill, DateTime on, bool paid});

/// The month as a thread with a knot on every day a bill is due, as high as
/// its amount (ADR-0043). Dragging along it stops at those days. The calendar
/// below says the same to a screen reader.
class BillThread extends StatelessWidget {
  const BillThread({
    super.key,
    required this.month,
    required this.today,
    required this.day,
    required this.marks,
    required this.colorOf,
    required this.onDay,
  });

  final DateTime month;
  final DateTime today;

  /// The picked day; null is the whole month.
  final DateTime? day;
  final List<DayMark> marks;
  final Color Function(DayMark) colorOf;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final knots = <int, List<DayMark>>{};
    for (final m in marks) {
      (knots[m.on.day] ??= []).add(m);
    }

    void pick(double x, double width) {
      if (knots.isEmpty) return;
      final at = x / width * days + 0.5;
      final near = knots.keys.reduce(
        (a, b) => (b - at).abs() < (a - at).abs() ? b : a,
      );
      if (near == day?.day) return;
      HapticFeedback.selectionClick();
      onDay(DateTime(month.year, month.month, near));
    }

    final still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) => pick(d.localPosition.dx, box.maxWidth),
          onHorizontalDragStart: (d) => pick(d.localPosition.dx, box.maxWidth),
          onHorizontalDragUpdate: (d) => pick(d.localPosition.dx, box.maxWidth),
          // The knots are tied anew when the month changes.
          child: TweenAnimationBuilder(
            key: ValueKey(month),
            tween: Tween<double>(begin: still ? 1 : 0, end: 1),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            builder: (context, grown, _) => CustomPaint(
              size: Size(box.maxWidth, 84),
              painter: _ThreadPainter(
                days: days,
                knots: knots,
                colorOf: colorOf,
                today: DateUtils.isSameMonth(month, today) ? today.day : null,
                picked: day?.day,
                grown: grown,
                line: colors.outlineVariant,
                ink: colors.onSurface,
                label: theme.textTheme.labelSmall!.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThreadPainter extends CustomPainter {
  _ThreadPainter({
    required this.days,
    required this.knots,
    required this.colorOf,
    required this.today,
    required this.picked,
    required this.grown,
    required this.line,
    required this.ink,
    required this.label,
  });

  final int days;
  final Map<int, List<DayMark>> knots;
  final Color Function(DayMark) colorOf;
  final int? today;
  final int? picked;
  final double grown;
  final Color line;
  final Color ink;
  final TextStyle label;

  @override
  void paint(Canvas canvas, Size size) {
    const labels = 16.0;
    final high = size.height - labels;
    final mid = high / 2;
    final step = size.width / days;
    double at(int day) => (day - 0.5) * step;

    canvas.drawLine(
      Offset(0, mid),
      Offset(size.width, mid),
      Paint()
        ..color = line
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );

    int sum(List<DayMark> on) =>
        on.fold(0, (sum, m) => sum + m.bill.amountMinor);
    final most = knots.values.map(sum).fold(1, math.max);
    final wide = math.min(step * 1.1, 14.0);
    for (final MapEntry(key: day, value: on) in knots.entries) {
      final x = at(day);
      // The square root keeps a small bill visible beside the rent.
      final tall =
          (7 + (mid - 9) * math.sqrt(sum(on) / most)) * grown.clamp(0.0, 1.0);
      final knot = Path()
        ..moveTo(x - wide, mid)
        ..cubicTo(
          x - wide * 0.4,
          mid,
          x - wide * 0.5,
          mid - tall,
          x,
          mid - tall,
        )
        ..cubicTo(
          x + wide * 0.5,
          mid - tall,
          x + wide * 0.4,
          mid,
          x + wide,
          mid,
        )
        ..cubicTo(
          x + wide * 0.4,
          mid,
          x + wide * 0.5,
          mid + tall,
          x,
          mid + tall,
        )
        ..cubicTo(
          x - wide * 0.5,
          mid + tall,
          x - wide * 0.4,
          mid,
          x - wide,
          mid,
        )
        ..close();
      final due = on.where((m) => !m.paid).firstOrNull;
      final faded = picked != null && picked != day;
      canvas.drawPath(
        knot,
        Paint()
          ..color = colorOf(
            due ?? on.first,
          ).withValues(alpha: due == null ? 0.5 : (faded ? 0.45 : 1)),
      );
    }

    // Today, or the picked day, crosses the thread.
    final cross = picked ?? today;
    if (cross != null) {
      canvas.drawLine(
        Offset(at(cross), 0),
        Offset(at(cross), high),
        Paint()
          ..color = picked == null ? ink.withValues(alpha: 0.4) : ink
          ..strokeWidth = picked == null ? 1 : 2,
      );
    }

    for (final day in {1, 10, 20, days}) {
      final text = TextPainter(
        text: TextSpan(text: '$day', style: label),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(
        canvas,
        Offset(
          (at(day) - text.width / 2).clamp(0, size.width - text.width),
          size.height - text.height,
        ),
      );
      text.dispose();
    }
  }

  @override
  bool shouldRepaint(_ThreadPainter old) => true;
}
