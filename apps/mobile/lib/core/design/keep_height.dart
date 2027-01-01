import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Gives the [KeepHeight]s below it one height, that of the tallest, also the
/// ones that are laid out but hidden.
class SameHeight extends StatefulWidget {
  const SameHeight({super.key, required this.child});

  final Widget child;

  @override
  State<SameHeight> createState() => _SameHeightState();
}

class _SameHeightState extends State<SameHeight> {
  final _group = _Group();

  @override
  Widget build(BuildContext context) =>
      _Grouped(group: _group, child: widget.child);
}

class _Grouped extends InheritedWidget {
  const _Grouped({required this.group, required super.child});

  final _Group group;

  @override
  bool updateShouldNotify(_Grouped old) => group != old.group;
}

class _Group {
  final members = <_KeepHeight>{};
  var tallest = 0.0;

  void grew(double height) {
    if (height <= tallest) return;
    tallest = height;
    // The others are laid out again after this layout.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final box in members) {
        if (box.size.height < box.constraints.constrainHeight(tallest)) {
          box.markNeedsLayout();
        }
      }
    });
  }
}

/// Never gets shorter while it is on screen. A sheet as tall as its content
/// would otherwise jump each time a choice hides a field (ADR-0049).
class KeepHeight extends SingleChildRenderObjectWidget {
  const KeepHeight({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _KeepHeight(
    context.dependOnInheritedWidgetOfExactType<_Grouped>()?.group ?? _Group(),
  );
}

class _KeepHeight extends RenderProxyBox {
  _KeepHeight(this._group);

  final _Group _group;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _group.members.add(this);
  }

  @override
  void detach() {
    _group.members.remove(this);
    super.detach();
  }

  @override
  void performLayout() {
    child!.layout(
      constraints.copyWith(
        minHeight: math.min(
          math.max(constraints.minHeight, _group.tallest),
          constraints.maxHeight,
        ),
      ),
      parentUsesSize: true,
    );
    size = child!.size;
    _group.grew(size.height);
  }
}

/// The scrolling content of a sheet that keeps its height. Shorter content is
/// stretched to it, never past what fits on the screen, so what sits at the
/// bottom stays there and in sight.
class KeepHeightScroll extends StatelessWidget {
  const KeepHeightScroll({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.controller,
  });

  final Widget child;
  final EdgeInsets padding;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) => KeepHeight(
    child: LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        controller: controller,
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(0, box.minHeight - padding.vertical),
          ),
          child: child,
        ),
      ),
    ),
  );
}
