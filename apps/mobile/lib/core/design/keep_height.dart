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
