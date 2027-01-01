import 'package:flutter/material.dart';

import 'knot_art.dart';

/// A short wait: a thread runs along the knot and ties it (ADR-0083). For a
/// page to come there is `Loading`. Still, and tied, with Reduce Motion.
class KnotLoader extends StatefulWidget {
  const KnotLoader({super.key, this.size = 22, this.color});

  final double size;

  /// Null is the colour of the text around it.
  final Color? color;

  @override
  State<KnotLoader> createState() => _KnotLoaderState();
}

class _KnotLoaderState extends State<KnotLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run;

  @override
  void initState() {
    super.initState();
    _run = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _run.stop();
    } else if (!_run.isAnimating) {
      _run.repeat();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(widget.size),
      painter: _Tying(
        _run,
        widget.color ??
            DefaultTextStyle.of(context).style.color ??
            Theme.of(context).colorScheme.onSurface,
        still: MediaQuery.disableAnimationsOf(context),
      ),
    ),
  );
}

class _Tying extends CustomPainter {
  _Tying(this.run, this.ink, {required this.still}) : super(repaint: run);

  final Animation<double> run;
  final Color ink;
  final bool still;

  static final _knot = KnotPaths.round.computeMetrics().first;
  static final _bounds = KnotPaths.round.getBounds();

  @override
  void paint(Canvas canvas, Size size) {
    const line = 9.0;
    final scale = size.shortestSide / (_bounds.longestSide + line);
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-_bounds.center.dx, -_bounds.center.dy);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = line
      ..strokeCap = StrokeCap.round;
    if (still) {
      canvas.drawPath(KnotPaths.round, paint..color = ink);
      return;
    }
    canvas.drawPath(KnotPaths.round, paint..color = ink.withValues(alpha: 0.2));
    // Ties in the first half, and runs on out of itself in the second.
    final t = run.value;
    final head = Curves.easeInOut.transform((t * 2).clamp(0, 1));
    final tail = Curves.easeInOut.transform((t * 2 - 1).clamp(0, 1));
    canvas.drawPath(
      _knot.extractPath(tail * _knot.length, head * _knot.length),
      paint..color = ink,
    );
  }

  @override
  bool shouldRepaint(_Tying old) => old.ink != ink || old.still != still;
}
