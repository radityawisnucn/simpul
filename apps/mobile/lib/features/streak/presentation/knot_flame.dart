import 'dart:math' as math;
import 'dart:ui';

import '../../../core/design/knot_art.dart';
import '../../../core/design/svg_path.dart';

/// Simpul's knot, set on fire (ADR-0058): the thread of the logo with the same
/// three crossings, its loops drawn out into three tongues.
abstract final class KnotFlame {
  /// The box a full flame fills; its foot is at (0, 0), the bottom middle.
  static const width = 98.0;
  static const height = 120.0;

  /// Stations along the thread: where it is in the logo (82 by 76), in the
  /// smallest flame and in the full one (100 by 126). A tip has a corner.
  static const _stations = <(Offset, Offset, Offset, bool)>[
    (Offset(41, 30), Offset(50, 77), Offset(49, 65), false),
    (Offset(66, 36), Offset(70, 83), Offset(75, 74), false),
    (Offset(82, 59), Offset(88, 66), Offset(94, 44), true),
    (Offset(77, 71), Offset(95, 97), Offset(99, 88), false),
    (Offset(62, 76), Offset(74, 121), Offset(75, 120), false),
    (Offset(41, 67), Offset(50, 121), Offset(50, 120), false),
    (Offset(25, 46), Offset(26, 97), Offset(24, 92), false),
    (Offset(24, 14), Offset(35, 64), Offset(33, 50), false),
    (Offset(41, 0), Offset(56, 30), Offset(60, 0), true),
    (Offset(58, 14), Offset(66, 64), Offset(67, 47), false),
    (Offset(57, 46), Offset(75, 97), Offset(77, 92), false),
    (Offset(41, 67), Offset(50, 121), Offset(50, 120), false),
    (Offset(20, 76), Offset(26, 121), Offset(25, 120), false),
    (Offset(5, 71), Offset(5, 97), Offset(1, 88), false),
    (Offset(0, 59), Offset(14, 62), Offset(9, 36), true),
    (Offset(16, 36), Offset(31, 83), Offset(26, 74), false),
  ];
  static const _between = 8;

  static final List<Offset> _logo = () {
    final line = svgPath(KnotPaths.knot.$2).computeMetrics().first;
    // The station's place on the thread, looking onward from the last one:
    // the crossings are passed twice.
    final at = <double>[];
    for (final (p, _, _, _) in _stations) {
      final from = at.isEmpty ? 0.0 : at.last;
      var best = from, near = double.infinity;
      for (var d = from; d < from + line.length * 0.16; d += 0.5) {
        final o = line.getTangentForOffset(math.min(d, line.length))!.position;
        final far = (o - p).distance;
        if (far < near) (best, near) = (d, far);
      }
      at.add(best);
    }
    return [
      for (var i = 0; i < at.length; i++)
        for (var j = 0; j < _between; j++)
          line
                  .getTangentForOffset(
                    at[i] +
                        ((i + 1 < at.length ? at[i + 1] : line.length) -
                                at[i]) *
                            j /
                            _between,
                  )!
                  .position -
              const Offset(41, 76),
    ];
  }();

  /// The bright heart from day 100, in the loop in the middle.
  static final Path heart = Path()
    ..moveTo(2, -50)
    ..cubicTo(4, -40, 14, -34, 14, -23)
    ..cubicTo(14, -15, 8, -10, 0, -10)
    ..cubicTo(-8, -10, -14, -15, -14, -23)
    ..cubicTo(-14, -33, -3, -38, 2, -50)
    ..close();

  static List<Offset> _spline(Offset Function(int) p) {
    final n = _stations.length;
    // A corner has no tangent of its own; its neighbours aim at it.
    Offset tangent(int i) => _stations[i % n].$4
        ? Offset.zero
        : (p((i + 1) % n) - p((i - 1 + n) % n)) / 2;
    return [
      for (var i = 0; i < n; i++)
        for (var j = 0; j < _between; j++)
          () {
            final s = j / _between, s2 = s * s, s3 = s2 * s;
            return p(i) * (2 * s3 - 3 * s2 + 1) +
                tangent(i) * (s3 - 2 * s2 + s) +
                p((i + 1) % n) * (3 * s2 - 2 * s3) +
                tangent(i + 1) * (s3 - s2) -
                const Offset(50, 126);
          }(),
    ];
  }

  static final _small = _spline((i) => _stations[i].$2);
  static final _full = _spline((i) => _stations[i].$3);

  /// The thread at [heat] 0, the logo, to 1, a flame, [grown] from the
  /// smallest at 0 to the full one at 1. [t] is the clock of the flicker, the
  /// same at 0 and 1, and [life] how much of it shows.
  static Path path({
    double heat = 1,
    required double grown,
    double t = 0,
    double life = 0,
  }) {
    final turn = t * 2 * math.pi;
    final count = _logo.length;
    final p = [
      for (var i = 0; i < count; i++)
        () {
          final burning = Offset.lerp(_small[i], _full[i], grown)!;
          final o = Offset.lerp(_logo[i], burning, heat)!;
          if (life == 0) return o;
          // Waves climb from the foot, wider towards the tips.
          final h = (-o.dy / height).clamp(0.0, 1.2);
          final wave =
              math.sin(turn - 5 * h + o.dx * 0.03) +
              0.45 * math.sin(2 * turn - 9 * h + 1);
          return o +
              Offset(
                    7 * h * h * wave,
                    -5 * h * h * math.sin(2 * turn + o.dx * 0.06),
                  ) *
                  (life * heat);
        }(),
    ];
    final path = Path()..moveTo(p.first.dx, p.first.dy);
    for (final o in p.skip(1)) {
      path.lineTo(o.dx, o.dy);
    }
    return path..close();
  }
}
