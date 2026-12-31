import 'package:flutter/material.dart';

import 'motion.dart';

/// A button that goes along to the next page: it lies over both while they
/// change, then becomes the button there (ADR-0074).
class ButtonFlight {
  ButtonFlight._(this._entry, this._at);

  final OverlayEntry _entry;
  final ValueNotifier<Rect> _at;

  static ButtonFlight? _now;

  /// Leaves with [child] from where [from] is.
  static void leave(BuildContext from, Widget child) {
    if (MediaQuery.disableAnimationsOf(from)) return;
    final overlay = Overlay.of(from, rootOverlay: true);
    final at = ValueNotifier(_rectOf(from, overlay.context));
    final entry = OverlayEntry(
      builder: (context) => ValueListenableBuilder(
        valueListenable: at,
        builder: (context, rect, child) =>
            Positioned.fromRect(rect: rect, child: child!),
        child: IgnorePointer(child: ExcludeSemantics(child: child)),
      ),
    );
    _now?._land();
    _now = ButtonFlight._(entry, at);
    overlay.insert(entry);
  }

  static Rect _rectOf(BuildContext of, BuildContext within) {
    final box = of.findRenderObject()! as RenderBox;
    return box.localToGlobal(Offset.zero, ancestor: within.findRenderObject()) &
        box.size;
  }

  void _land() {
    if (_now == this) _now = null;
    _entry.remove();
    // The entry leaves the tree with the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _at.dispose());
  }
}

/// Where a [ButtonFlight] ends: [child] shows once it is here.
class FlightTarget extends StatefulWidget {
  const FlightTarget({super.key, required this.child});

  final Widget child;

  @override
  State<FlightTarget> createState() => _FlightTargetState();
}

class _FlightTargetState extends State<FlightTarget>
    with SingleTickerProviderStateMixin {
  AnimationController? _t;
  ButtonFlight? _flight = ButtonFlight._now;

  @override
  void initState() {
    super.initState();
    final flight = _flight;
    if (flight == null) return;
    final t = _t = AnimationController(vsync: this, duration: motionTime * 1.5);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final way = RectTween(
        begin: flight._at.value,
        end: ButtonFlight._rectOf(
          context,
          Overlay.of(context, rootOverlay: true).context,
        ),
      ).animate(CurvedAnimation(parent: t, curve: motionCurve));
      t
        ..addListener(() => flight._at.value = way.value!)
        ..forward().then((_) => setState(_done));
    });
  }

  void _done() {
    _flight?._land();
    _flight = null;
  }

  @override
  void dispose() {
    _t?.dispose();
    _done();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Opacity(opacity: _flight == null ? 1 : 0, child: widget.child);
}
