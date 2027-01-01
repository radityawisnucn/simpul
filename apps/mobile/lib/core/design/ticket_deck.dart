import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'motion.dart';
import '../../l10n/gen/app_localizations.dart';
import 'notched_card.dart';

/// Where item [i] of [count] lies from the front at [at], the short way
/// round: 0 is the front, -1 the one before it.
double orbitOffset(int i, double at, int count) {
  final d = (i - at) % count;
  return d > count / 2 ? d - count : d;
}

/// Turns [count] items past a front place by dragging along [axis], and stops
/// with one of them in front.
class OrbitTurn extends StatefulWidget {
  const OrbitTurn({
    super.key,
    required this.count,
    required this.axis,
    required this.step,
    required this.front,
    required this.onFront,
    required this.builder,
  });

  final int count;
  final Axis axis;

  /// How far a drag goes for one item.
  final double step;
  final int front;
  final ValueChanged<int> onFront;
  final Widget Function(BuildContext, double at, ValueChanged<int> go) builder;

  @override
  State<OrbitTurn> createState() => OrbitTurnState();
}

class OrbitTurnState extends State<OrbitTurn>
    with SingleTickerProviderStateMixin {
  late final _at = AnimationController.unbounded(
    vsync: this,
    value: widget.front.toDouble(),
  )..addListener(_moved);

  /// The last front reported.
  late var _front = widget.front;

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  void _moved() {
    final front = _at.value.round() % widget.count;
    if (front == _front) return;
    _front = front;
    HapticFeedback.selectionClick();
    widget.onFront(front);
  }

  void _settle(double to) {
    final still = MediaQuery.disableAnimationsOf(context);
    if (still) {
      _at.value = to;
    } else {
      _at.animateTo(
        to,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  /// Turns to item [i], the short way round.
  void go(int i) {
    final at = _at.value.roundToDouble();
    _settle(at + orbitOffset(i, at, widget.count));
  }

  void _drag(DragUpdateDetails d) => _at.value -= d.primaryDelta! / widget.step;

  void _end(DragEndDetails d) {
    // A flick goes on for a bit, three items at most.
    final on = -(d.primaryVelocity ?? 0) / widget.step * 0.16;
    _settle((_at.value + on.clamp(-3.0, 3.0)).roundToDouble());
  }

  @override
  Widget build(BuildContext context) {
    final across = widget.axis == Axis.horizontal;
    void stop(DragDownDetails _) => _at.stop();
    // A touch that never became a drag: back on an item, unless it was a tap
    // that already sent it to another.
    void cancel() {
      if (!_at.isAnimating) _settle(_at.value.roundToDouble());
    }

    return GestureDetector(
      onHorizontalDragDown: across ? stop : null,
      onHorizontalDragUpdate: across ? _drag : null,
      onHorizontalDragEnd: across ? _end : null,
      onHorizontalDragCancel: across ? cancel : null,
      onVerticalDragDown: across ? null : stop,
      onVerticalDragUpdate: across ? null : _drag,
      onVerticalDragEnd: across ? null : _end,
      onVerticalDragCancel: across ? null : cancel,
      child: AnimatedBuilder(
        animation: _at,
        builder: (context, _) => widget.builder(context, _at.value, go),
      ),
    );
  }
}

/// Tickets side by side, one in the middle; the others come forward with a
/// drag or a tap (ADR-0041).
class TicketDeck extends StatelessWidget {
  const TicketDeck({
    super.key,
    required this.turn,
    required this.count,
    required this.front,
    required this.onFront,
    required this.keyOf,
    required this.builder,
  });

  /// Keeps the place when what is around the deck changes, and turns it.
  final GlobalKey<OrbitTurnState> turn;
  final int count;
  final int front;
  final ValueChanged<int> onFront;
  final String Function(int i) keyOf;

  /// Draws ticket `i`; `go` brings one forward.
  final Widget Function(BuildContext, int i, ValueChanged<int> go) builder;

  @override
  Widget build(BuildContext context) {
    // Large text needs a taller ticket.
    final height = 400 + 200 * (MediaQuery.textScalerOf(context).scale(1) - 1);
    return LayoutBuilder(
      builder: (context, box) {
        final width = math.min(box.maxWidth * 0.78, 320.0);
        return OrbitTurn(
          key: turn,
          count: count,
          axis: Axis.horizontal,
          step: width,
          front: front,
          onFront: onFront,
          builder: (context, at, go) {
            double off(int i) => orbitOffset(i, at, count);
            final order = [
              for (var i = 0; i < count; i++)
                // The rest is off the screen.
                if (off(i).abs() < 1.7) i,
            ]..sort((a, b) => off(b).abs().compareTo(off(a).abs()));
            return SizedBox(
              width: box.maxWidth,
              height: height + 18,
              child: Stack(
                alignment: Alignment.topCenter,
                clipBehavior: Clip.none,
                children: [
                  for (final i in order)
                    KeyedSubtree(
                      key: ValueKey(keyOf(i)),
                      child: Transform.translate(
                        offset: Offset(
                          off(i) * width * 0.98,
                          math.min(off(i).abs(), 1.0) * 18,
                        ),
                        child: Transform.rotate(
                          angle: off(i).clamp(-1.0, 1.0) * 0.08,
                          child: SizedBox(
                            width: width,
                            height: height,
                            child: builder(context, i, go),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// How tall the part below the dashed line of a ticket is.
double ticketStubHeight(BuildContext context) =>
    64 * math.max(1, MediaQuery.textScalerOf(context).scale(1));

/// Round corners, and a bite out of each side where the stub tears off.
class TicketClipper extends CustomClipper<Path> {
  const TicketClipper(this.stub);

  final double stub;

  @override
  Path getClip(Size size) {
    final y = size.height - stub;
    return Path.combine(
      PathOperation.difference,
      Path()..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(32)),
      ),
      Path()
        ..addOval(Rect.fromCircle(center: Offset(0, y), radius: 11))
        ..addOval(Rect.fromCircle(center: Offset(size.width, y), radius: 11)),
    );
  }

  @override
  bool shouldReclip(TicketClipper old) => old.stub != stub;
}

/// The dashed last ticket: one more.
class NewTicket extends StatelessWidget {
  const NewTicket({
    super.key,
    required this.id,
    required this.label,
    required this.hint,
    required this.onTap,
  });

  final String id;
  final String label;
  final String hint;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      container: true,
      identifier: id,
      button: true,
      child: PressScale(
        child: CustomPaint(
          foregroundPainter: DashedPainter(colors.outline, radius: 32),
          child: Material(
            color: colors.surface,
            borderRadius: BorderRadius.circular(32),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 12,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: colors.onSurface,
                      foregroundColor: colors.surface,
                      child: const Icon(Icons.add, size: 28),
                    ),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                    Text(
                      hint,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The arrows under a deck, and where in it the front one is.
class StepArrows extends StatelessWidget {
  const StepArrows({
    super.key,
    required this.count,
    required this.at,
    required this.onStep,
    required this.previousId,
    required this.nextId,
    required this.previousLabel,
    required this.nextLabel,
  });

  final int count;
  final int at;

  /// Gets -1 or 1.
  final ValueChanged<int> onStep;
  final String previousId;
  final String nextId;
  final String previousLabel;
  final String nextLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final time = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    Widget arrow(String id, IconData icon, String label, int by) => Semantics(
      identifier: id,
      child: IconButton.filled(
        icon: Icon(icon, size: 24),
        tooltip: label,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(48),
          backgroundColor: colors.secondaryContainer,
          foregroundColor: colors.onSurface,
        ),
        onPressed: () => onStep(by),
      ),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 20,
      children: [
        arrow(previousId, Icons.chevron_left, previousLabel, -1),
        Semantics(
          label: l10n.goalsPosition(at + 1, count),
          excludeSemantics: true,
          // More than fit beside the arrows: a figure.
          child: count > 9
              ? Text(
                  l10n.goalsPosition(at + 1, count),
                  style: theme.textTheme.titleSmall,
                )
              : Row(
                  spacing: 8,
                  children: [
                    for (var i = 0; i < count; i++)
                      AnimatedContainer(
                        duration: time,
                        width: i == at ? 24 : 8,
                        height: 8,
                        decoration: ShapeDecoration(
                          shape: const StadiumBorder(),
                          color: i == at
                              ? colors.onSurface
                              : colors.outlineVariant,
                        ),
                      ),
                  ],
                ),
        ),
        arrow(nextId, Icons.chevron_right, nextLabel, 1),
      ],
    );
  }
}
