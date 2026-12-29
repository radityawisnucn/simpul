import 'package:flutter/material.dart';

/// The one pace of cards, menus and filters: things that grow, fade or move
/// over in place.
const motionTime = Duration(milliseconds: 240);
const motionCurve = Curves.easeOutCubic;

/// [motionTime], or no time at all with Reduce Motion.
Duration motionOf(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : motionTime;

/// The same pace for a menu that drops down.
AnimationStyle menuMotionOf(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context)
    ? AnimationStyle.noAnimation
    : const AnimationStyle(
        curve: motionCurve,
        duration: motionTime,
        reverseDuration: Duration(milliseconds: 200),
      );

/// Grows and shrinks with its child, at once with Reduce Motion.
class SmoothSize extends StatelessWidget {
  const SmoothSize({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      // AnimatedSize asserts in layout when its duration is zero.
      MediaQuery.disableAnimationsOf(context)
      ? child
      : AnimatedSize(
          duration: motionTime,
          curve: motionCurve,
          alignment: Alignment.topCenter,
          child: child,
        );
}

/// Gives way a little under the finger, in place of the grey ink of whatever
/// button is inside. With Reduce Motion it dims instead of shrinking.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child});

  final Widget child;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  Offset? _down;

  void _set(Offset? down) {
    if ((down == null) != (_down == null)) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final pressed = _down != null;
    return Listener(
      onPointerDown: (e) => _set(e.position),
      // A finger that moves on is scrolling, not pressing.
      onPointerMove: (e) {
        if (_down case final at? when (e.position - at).distance > 18) {
          _set(null);
        }
      },
      onPointerUp: (_) => _set(null),
      onPointerCancel: (_) => _set(null),
      child: Theme(
        data: Theme.of(context).copyWith(
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          splashColor: Colors.transparent,
        ),
        child: AnimatedOpacity(
          opacity: still && pressed ? 0.7 : 1,
          duration: Duration.zero,
          child: AnimatedScale(
            scale: pressed && !still ? 0.97 : 1,
            // Down at once, back at the pace of everything else.
            duration: pressed ? const Duration(milliseconds: 90) : motionTime,
            curve: motionCurve,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
