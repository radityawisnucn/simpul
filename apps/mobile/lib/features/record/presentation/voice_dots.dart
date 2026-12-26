import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

import '../../../core/design/knot_art.dart';
import '../../../core/design/svg_path.dart';

/// Dots that rain into a wave while the recogniser listens, and gather into
/// Simpul's knot once the words are in (ADR-0035). The wave follows the words
/// that arrive: the recogniser gives no loudness.
class VoiceDots extends StatefulWidget {
  const VoiceDots({
    super.key,
    required this.heard,
    required this.raining,
    required this.gathered,
  });

  static const height = 220.0;

  /// How much has been heard; every change lifts the wave.
  final int heard;
  final bool raining;
  final bool gathered;

  @override
  State<VoiceDots> createState() => _VoiceDotsState();
}

class _VoiceDotsState extends State<VoiceDots> with TickerProviderStateMixin {
  late final _rain = createTicker(_tick);
  late final _gather = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  final _frame = ValueNotifier((time: 0.0, energy: _idle));
  var _last = Duration.zero;

  static const _idle = 0.4;

  bool get _still => MediaQuery.disableAnimationsOf(context);

  void _tick(Duration now) {
    final dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    final f = _frame.value;
    _frame.value = (
      time: f.time + math.min(dt, 0.05),
      energy: _idle + (f.energy - _idle) * math.exp(-1.6 * dt),
    );
  }

  void _follow() {
    final rain = widget.raining && !_still;
    if (!rain) _rain.stop();
    if (widget.gathered) {
      _still ? _gather.value = 1 : _gather.forward();
      return;
    }
    _gather.value = 0;
    if (rain && !_rain.isActive) {
      _last = Duration.zero;
      _rain.start();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(VoiceDots old) {
    super.didUpdateWidget(old);
    if (old.heard != widget.heard) {
      _frame.value = (time: _frame.value.time, energy: 1);
    }
    if (old.gathered != widget.gathered || old.raining != widget.raining) {
      _follow();
    }
  }

  @override
  void dispose() {
    _rain.dispose();
    _gather.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: const Size(double.infinity, VoiceDots.height),
          painter: _DotsPainter(
            _frame,
            _gather.drive(CurveTween(curve: Curves.easeInOutCubic)),
            ink: colors.onSurface,
            knot: colors.primary,
          ),
        ),
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.frame, this.gather, {required this.ink, required this.knot})
    : super(repaint: Listenable.merge([frame, gather]));

  final ValueNotifier<({double time, double energy})> frame;
  final Animation<double> gather;
  final Color ink;
  final Color knot;

  static const _pitch = 6.0;
  static const _falling = 70;

  /// Two lines of dots along the knot, a little apart, around its middle.
  static final List<Offset> _knot = [
    for (final m in svgPath(KnotPaths.knot.$2).computeMetrics())
      for (var i = 0; i < 130; i++)
        for (final side in const [-2.2, 2.2])
          if (m.getTangentForOffset(m.length * i / 130) case final t?)
            (t.position -
                    const Offset(41, 38) +
                    Offset(-t.vector.dy, t.vector.dx) * side) *
                1.7,
  ];

  /// How many dots are piled up at [x] (0..1 across).
  static double _pile(double x, double time, double energy) {
    double hill(double at, double width) =>
        math.exp(-math.pow((x - at) / width, 2).toDouble());
    final shape =
        hill(0.5 + 0.1 * math.sin(time * 1.7), 0.13) +
        0.6 * hill(0.36 + 0.06 * math.sin(time * 2.3 + 1), 0.07) +
        0.5 * hill(0.66 + 0.07 * math.sin(time * 1.9 + 4), 0.08);
    final grain = 0.75 + 0.25 * math.sin(x * 61 + time * 5);
    return 1 + 9 * energy * shape * grain;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final (:time, :energy) = frame.value;
    final points = <Offset>[];
    final columns = size.width ~/ _pitch;
    for (var c = 0; c < columns; c++) {
      final rows = _pile(c / columns, time, energy).floor();
      for (var r = 0; r < rows; r++) {
        points.add(
          Offset((c + 0.5) * _pitch, size.height - _pitch * (r + 0.5)),
        );
      }
    }
    for (var i = 0; i < _falling; i++) {
      // The golden ratio spreads the dots without a random source.
      final seed = i * 0.618034 % 1;
      final p = (time * (0.35 + 0.25 * seed) + seed * 7) % 1;
      final to = 0.5 + (seed - 0.5) * 0.7;
      final x = to + 0.1 * math.sin(p * 4 + i) * (1 - p);
      final floor =
          size.height - _pitch * (_pile(to, time, energy).floor() + 0.5);
      // From above the edge, where a slow start would draw a line of dots.
      final y = floor * (1.2 * p * p - 0.2);
      if (y > 0) points.add(Offset(x * size.width, y));
    }

    final g = gather.value;
    final paint = Paint()
      ..color = Color.lerp(ink, knot, g)!
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    if (g == 0) {
      canvas.drawPoints(PointMode.points, points, paint);
      return;
    }
    final middle = size.center(Offset.zero);
    canvas.drawPoints(PointMode.points, [
      for (final (i, to) in _knot.indexed)
        Offset.lerp(points[i * 7 % points.length], middle + to, g)!,
    ], paint);
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.ink != ink || old.knot != knot;
}
