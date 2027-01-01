import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Two choices side by side. It is one control: a tap anywhere on it changes
/// to the other choice (ADR-0037).
class PairSwitch<T> extends StatelessWidget {
  const PairSwitch({
    super.key,
    required this.id,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final String id;

  /// What is chosen here, for assistive technology.
  final String label;

  /// Value, text on the switch and the name that is read out.
  final ((T, String, String), (T, String, String)) options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (first, second) = options;
    final onSecond = selected == second.$1;
    final time = Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 200,
    );
    final text = MediaQuery.textScalerOf(context).scale(14);
    final segment = Size(math.max(48, text * 3.2), math.max(32, text * 2));

    return MergeSemantics(
      child: Semantics(
        identifier: id,
        button: true,
        label: label,
        value: (onSecond ? second : first).$3,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => onChanged((onSecond ? first : second).$1),
          child: ExcludeSemantics(
            // 38 high on screen, 46 to the finger.
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: ShapeDecoration(
                  color: colors.surface,
                  shape: const StadiumBorder(),
                ),
                child: SizedBox(
                  width: segment.width * 2,
                  height: segment.height,
                  child: Stack(
                    children: [
                      AnimatedAlign(
                        duration: time,
                        curve: Curves.easeOutCubic,
                        alignment: onSecond
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: SizedBox.fromSize(
                          size: segment,
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              color: colors.onSurface,
                              shape: const StadiumBorder(),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (final option in [first, second])
                            Expanded(
                              child: Center(
                                child: Text(
                                  option.$2,
                                  style: theme.textTheme.labelMedium!.copyWith(
                                    color: option.$1 == selected
                                        ? colors.surface
                                        : colors.onSurface,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
