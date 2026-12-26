import 'package:flutter/material.dart';

/// Shows [child], which writes [value]. When the value changes the old one
/// leaves upwards as the new one comes from below, on the same line
/// (ADR-0056).
class SmoothChange extends StatefulWidget {
  const SmoothChange(
    this.value, {
    super.key,
    required this.child,
    this.alignment = AlignmentDirectional.centerStart,
  });

  final String value;
  final Widget child;

  /// Where on the line the old one stood.
  final AlignmentGeometry alignment;

  @override
  State<SmoothChange> createState() => _SmoothChangeState();
}

class _SmoothChangeState extends State<SmoothChange>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  // Barely together: two amounts on one line are neither.
  late final _out = CurvedAnimation(
    parent: _clock,
    curve: const Interval(0, 0.45, curve: Curves.easeInCubic),
  );
  late final _in = CurvedAnimation(
    parent: _clock,
    curve: const Interval(0.35, 1, curve: Curves.easeOutCubic),
  );
  Widget? _old;

  @override
  void didUpdateWidget(SmoothChange old) {
    super.didUpdateWidget(old);
    if (old.value == widget.value) return;
    // A hidden amount may not be seen fading away (ADR-0047).
    final hides = old.value.contains('•') || widget.value.contains('•');
    if (hides || MediaQuery.disableAnimationsOf(context)) {
      _old = null;
      _clock.value = 1;
    } else {
      _old = old.child;
      _clock.forward(from: 0).whenComplete(() {
        if (mounted) setState(() => _old = null);
      });
    }
  }

  @override
  void dispose() {
    _out.dispose();
    _in.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget moving(Animation<double> t, double from, double to, Widget child) =>
        AnimatedBuilder(
          animation: t,
          builder: (context, child) => FractionalTranslation(
            translation: Offset(0, from + (to - from) * t.value),
            child: child,
          ),
          child: child,
        );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        moving(
          _in,
          0.45,
          0,
          FadeTransition(
            opacity: _in,
            // Read from the start.
            alwaysIncludeSemantics: true,
            child: widget.child,
          ),
        ),
        // It takes no room: the line is as wide as the new amount.
        if (_old case final old?)
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: OverflowBox(
                  alignment: widget.alignment,
                  minWidth: 0,
                  minHeight: 0,
                  maxWidth: double.infinity,
                  maxHeight: double.infinity,
                  child: moving(
                    _out,
                    0,
                    -0.45,
                    FadeTransition(opacity: ReverseAnimation(_out), child: old),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
