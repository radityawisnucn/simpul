import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../domain/bill.dart';

/// A bill on a day: due, or paid on it.
typedef DayMark = ({Bill bill, DateTime on, bool paid});

/// A bill in small: its letter on its colour, never a logo (ADR-0021).
class BillMark extends StatelessWidget {
  const BillMark({
    super.key,
    required this.name,
    required this.color,
    this.size = 40,
    this.faded = false,
    this.done = false,
  });

  final String name;
  final Color color;
  final double size;

  /// Paid or paused: the colour steps back, the letter stays readable.
  final bool faded;

  /// Paid: a tick in place of the letter.
  final bool done;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = faded ? theme.colorScheme.onSurface : Palet.putih;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: faded ? 0.36 : 1),
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        child: done
            ? Icon(Icons.check, size: size * 0.5, color: ink)
            : Text(
                name.characters.first.toUpperCase(),
                textScaler: TextScaler.noScaling,
                style: theme.textTheme.titleMedium!.copyWith(
                  color: ink,
                  fontSize: size * 0.42,
                  height: 1,
                ),
              ),
      ),
    );
  }
}
