import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'motion.dart';
import 'svg_path.dart';
import 'tokens.dart';

/// One place in the bar: icon path data (24 x 24 box), label and identifier.
typedef NavItem = ({String id, String label, String icon, Offset at});

/// The mockup's dark bead bar: five icons, Add in the middle (ADR-0019).
/// Drawn at 328 x 60 and scaled to the width it gets (ADR-0070).
class SimpulNavBar extends StatelessWidget {
  const SimpulNavBar({
    super.key,
    required this.items,
    required this.selected,
    required this.onTap,
  });

  final List<NavItem> items;

  /// Index of the active tab, or of Add while its card is open.
  final int selected;
  final ValueChanged<int> onTap;

  static const size = Size(328, 60);
  static const addIndex = 2;

  /// How high the bar is when it is [width] wide.
  static double heightFor(double width) => size.height * width / size.width;

  /// Free at each side of it.
  static const margin = 12.0;

  /// How far above the edge it floats where the system keeps [inset] free. A
  /// home indicator is a thin line low in that room, so the bar may reach into
  /// it; buttons fill it.
  static double lift(double inset) =>
      inset >= 48 ? inset + 8 : math.max(margin, inset - 4);

  /// A place is larger than its bead: 44 to the finger on the smallest phone.
  static const _place = Size(56, 60);

  /// Centres of the five places.
  static const _centres = [30.0, 97.0, 164.0, 231.0, 298.0];

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bar = dark ? WarnaDark.navBar : Warna.navBar;
    final icon = dark ? WarnaDark.navIcon : Warna.navIcon;
    final active = dark ? WarnaDark.navActive : Warna.navActive;
    return FittedBox(
      fit: BoxFit.fitWidth,
      child: SizedBox.fromSize(
        size: size,
        child: CustomPaint(
          painter: _BarPainter(bar),
          // Ink and the focus highlight must paint above the bar, not under it.
          child: Material(
            type: MaterialType.transparency,
            child: Stack(
              children: [
                // The bead slides to the tab that was picked (ADR-0034).
                AnimatedPositioned(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : motionTime,
                  curve: Curves.easeOutCubic,
                  left: _centres[selected] - 24,
                  top: 6,
                  width: 48,
                  height: 48,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active,
                    ),
                  ),
                ),
                for (var i = 0; i < items.length; i++)
                  Positioned(
                    left: _centres[i] - _place.width / 2,
                    top: 0,
                    child: Semantics(
                      identifier: items[i].id,
                      label: items[i].label,
                      button: true,
                      selected: i == selected,
                      child: InkResponse(
                        onTap: () => onTap(i),
                        radius: 30,
                        // The bead answers a press; focus still shows.
                        splashFactory: NoSplash.splashFactory,
                        highlightColor: Colors.transparent,
                        hoverColor: Colors.transparent,
                        child: SizedBox.fromSize(
                          size: _place,
                          child: Center(
                            child: CustomPaint(
                              size: const Size.square(24),
                              painter: _IconPainter(items[i], icon),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter(this.color);

  final Color color;

  static const _shape =
      'M0 30C0 13.431 13.431 0 30 0L97 0C104.074 0.001 110.921 2.501 116.33 '
      '7.06C124.519 13.955 136.481 13.955 144.67 7.06C155.839 -2.35 172.161 '
      '-2.35 183.33 7.06C191.519 13.955 203.481 13.955 211.67 7.06C217.079 '
      '2.501 223.926 0.001 231 0L298 0C314.569 0 328 13.431 328 30C328 46.569 '
      '314.569 60 298 60L231 60C223.926 59.999 217.079 57.499 211.67 52.94C'
      '203.481 46.045 191.519 46.045 183.33 52.94C172.161 62.35 155.839 62.35 '
      '144.67 52.94C136.481 46.045 124.519 46.045 116.33 52.94C110.921 57.499 '
      '104.074 59.999 97 60L30 60C13.431 60 0 46.569 0 30Z';

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawPath(svgPath(_shape), Paint()..color = color);

  @override
  bool shouldRepaint(_BarPainter old) => old.color != color;
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.item, this.color);

  final NavItem item;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    svgPath(item.icon).shift(item.at),
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.color != color || old.item != item;
}
