import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Never gets shorter while it is on screen. A sheet as tall as its content
/// would otherwise jump each time a choice hides a field (ADR-0049).
class KeepHeight extends SingleChildRenderObjectWidget {
  const KeepHeight({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _KeepHeight();
}

class _KeepHeight extends RenderProxyBox {
  var _tallest = 0.0;

  @override
  void performLayout() {
    child!.layout(
      constraints.copyWith(
        minHeight: math.min(
          math.max(constraints.minHeight, _tallest),
          constraints.maxHeight,
        ),
      ),
      parentUsesSize: true,
    );
    size = child!.size;
    _tallest = math.max(_tallest, size.height);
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
