import 'package:flutter/material.dart';

/// A tap without ink: nothing is drawn when it is pressed or hovered
/// (ADR-0050). [builder] gets whether the keyboard focus must show.
class QuietTap extends StatefulWidget {
  const QuietTap({super.key, required this.onTap, required this.builder});

  final VoidCallback onTap;
  final Widget Function(BuildContext context, bool focused) builder;

  @override
  State<QuietTap> createState() => _QuietTapState();
}

class _QuietTapState extends State<QuietTap> {
  var _focused = false;

  @override
  Widget build(BuildContext context) => FocusableActionDetector(
    mouseCursor: SystemMouseCursors.click,
    onShowFocusHighlight: (on) => setState(() => _focused = on),
    actions: {
      ActivateIntent: CallbackAction<ActivateIntent>(
        onInvoke: (_) => widget.onTap(),
      ),
    },
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: widget.builder(context, _focused),
    ),
  );
}
