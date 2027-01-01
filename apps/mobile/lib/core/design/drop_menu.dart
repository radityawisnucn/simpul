import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';

import 'motion.dart';
import 'select_field.dart' show menuShape;
import 'tokens.dart';

/// A menu lies over cards: in the dark it is lighter than they are.
Color menuColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? WarnaDark.navBar
    : Theme.of(context).colorScheme.surface;

/// A button that drops a menu under it. The menu unrolls and fades on its way
/// in and does the same backwards on its way out; the one of Material is gone
/// at once when it closes (ADR-0071). Takes [PopupMenuItem]s.
class DropMenu<T> extends StatefulWidget {
  const DropMenu({
    super.key,
    required this.itemBuilder,
    required this.onSelected,
    this.child,
    this.builder,
    this.icon,
    this.style,
    this.tooltip,
    this.enabled = true,
    this.borderRadius,
    this.constraints = const BoxConstraints(minWidth: 160, maxWidth: 280),
  });

  final List<PopupMenuEntry<T>> Function(BuildContext context) itemBuilder;
  final ValueChanged<T> onSelected;

  /// One of these three is the button. [builder] knows whether it is open.
  final Widget? child;
  final Widget Function(BuildContext context, bool open)? builder;
  final Widget? icon;
  final ButtonStyle? style;

  final String? tooltip;
  final bool enabled;
  final BorderRadius? borderRadius;
  final BoxConstraints constraints;

  @override
  State<DropMenu<T>> createState() => _DropMenuState<T>();
}

class _DropMenuState<T> extends State<DropMenu<T>> {
  var _open = false;

  Future<void> _show() async {
    final navigator = Navigator.of(context);
    final box = context.findRenderObject()! as RenderBox;
    final over = navigator.overlay!.context.findRenderObject()! as RenderBox;
    setState(() => _open = true);
    final picked = navigator.push(
      _DropRoute<T>(
        button: box.localToGlobal(Offset.zero, ancestor: over) & box.size,
        items: widget.itemBuilder(context),
        constraints: widget.constraints,
        themes: InheritedTheme.capture(from: context, to: navigator.context),
        barrierLabel: MaterialLocalizations.of(
          context,
        ).modalBarrierDismissLabel,
        label: widget.tooltip,
        still: MediaQuery.disableAnimationsOf(context),
      ),
    );
    final value = await picked;
    if (!mounted) return;
    setState(() => _open = false);
    if (value != null) widget.onSelected(value);
  }

  @override
  Widget build(BuildContext context) {
    final onTap = widget.enabled ? _show : null;
    if (widget.icon case final icon?) {
      return IconButton(
        icon: icon,
        style: widget.style,
        tooltip: widget.tooltip,
        onPressed: onTap,
      );
    }
    final ink = InkWell(
      borderRadius: widget.borderRadius,
      onTap: onTap,
      child: widget.builder?.call(context, _open) ?? widget.child,
    );
    // It gives way under the finger: ink would flash over what it lies on. A
    // [builder] is a card that does so as a whole.
    final button = widget.builder == null ? PressScale(child: ink) : ink;
    return widget.tooltip == null
        ? button
        : Tooltip(message: widget.tooltip, child: button);
  }
}

class _DropRoute<T> extends PopupRoute<T> {
  _DropRoute({
    required this.button,
    required this.items,
    required this.constraints,
    required this.themes,
    required this.barrierLabel,
    required this.label,
    required this.still,
  });

  final Rect button;
  final List<PopupMenuEntry<T>> items;
  final BoxConstraints constraints;
  final CapturedThemes themes;
  final String? label;
  final bool still;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => still ? Duration.zero : motionTime;

  @override
  Duration get reverseTransitionDuration =>
      still ? Duration.zero : const Duration(milliseconds: 200);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    // The same curve both ways: it leaves as fast as it came.
    final t = animation.drive(CurveTween(curve: Curves.easeInOutCubic));
    final menu = Semantics(
      role: SemanticsRole.menu,
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: label,
      child: ConstrainedBox(
        constraints: constraints,
        child: IntrinsicWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            ),
          ),
        ),
      ),
    );
    return CustomSingleChildLayout(
      delegate: _Under(button, MediaQuery.paddingOf(context)),
      child: themes.wrap(
        FadeTransition(
          opacity: t,
          child: Material(
            color: menuColor(context),
            elevation: 8,
            shadowColor: Colors.black45,
            shape: menuShape,
            clipBehavior: Clip.antiAlias,
            child: AnimatedBuilder(
              animation: t,
              builder: (context, child) => Align(
                alignment: Alignment.topCenter,
                widthFactor: 1,
                heightFactor: 0.4 + 0.6 * t.value,
                child: child,
              ),
              child: menu,
            ),
          ),
        ),
      ),
    );
  }
}

/// Under [button], or above it where there is more room, and always on screen.
class _Under extends SingleChildLayoutDelegate {
  const _Under(this.button, this.padding);

  final Rect button;
  final EdgeInsets padding;

  static const _gap = 6.0;
  static const _edge = 8.0;

  double _below(Size size) =>
      size.height - padding.bottom - _edge - button.bottom - _gap;
  double get _above => button.top - _gap - padding.top - _edge;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final size = constraints.biggest;
    return BoxConstraints(
      maxWidth: size.width - 2 * _edge,
      maxHeight: math.max(96, math.max(_below(size), _above)),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    final right = button.center.dx > size.width / 2;
    final x = right ? button.right - child.width : button.left;
    // While it unrolls it is lower than it will be: decided by the room only.
    final under = _below(size) >= 280 || _below(size) >= _above;
    final y = under ? button.bottom + _gap : button.top - _gap - child.height;
    return Offset(
      x.clamp(_edge, math.max(_edge, size.width - child.width - _edge)),
      math.max(padding.top + _edge, y),
    );
  }

  @override
  bool shouldRelayout(_Under old) =>
      old.button != button || old.padding != padding;
}
