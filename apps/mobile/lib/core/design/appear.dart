import 'package:flutter/material.dart';

/// Comes in once, [index] places after the first one: up a little, out of a
/// slightly smaller size (ADR-0074). At once with Reduce Motion.
class Appear extends StatefulWidget {
  const Appear({
    super.key,
    required this.index,
    this.still = false,
    required this.child,
  });

  final int index;

  /// It was here before: there at once.
  final bool still;
  final Widget child;

  static const _step = 50;
  static const _time = 380;

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  // Later ones do not wait: what is below the fold is there when it is seen.
  late final _wait = widget.index.clamp(0, 9) * Appear._step;
  late final _t = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _wait + Appear._time),
  );
  late final _in = CurvedAnimation(
    parent: _t,
    curve: Interval(
      _wait / (_wait + Appear._time),
      1,
      curve: Curves.easeOutCubic,
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.still || MediaQuery.disableAnimationsOf(context)) {
      _t.value = 1;
    } else if (!_t.isCompleted) {
      _t.forward();
    }
  }

  @override
  void dispose() {
    _in.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _in,
    child: AnimatedBuilder(
      animation: _in,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, 18 * (1 - _in.value)),
        child: Transform.scale(scale: 0.96 + 0.04 * _in.value, child: child),
      ),
      child: widget.child,
    ),
  );
}
