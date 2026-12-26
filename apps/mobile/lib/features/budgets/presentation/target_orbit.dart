import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/color_stack.dart';
import '../../../core/design/rolling_text.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../domain/target_progress.dart';
import 'target_saver.dart';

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

void _new(BuildContext context) => context.push('/targets/new');

/// The goals as a list that turns: the one in the middle shows its figure and
/// its hundred dots above, and can be saved into below (ADR-0028).
class TargetWheel extends ConsumerStatefulWidget {
  const TargetWheel({super.key, required this.targets});

  final List<Envelope> targets;

  @override
  ConsumerState<TargetWheel> createState() => _TargetWheelState();
}

class _TargetWheelState extends ConsumerState<TargetWheel> {
  var _front = 0;

  /// The list keeps its place, and a drag its hold, when what is around it
  /// changes with the goal in the middle.
  final _list = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = ref.watch(moneyViewProvider.select((v) => v.currency));
    final targets = widget.targets;
    final count = targets.length + 1;
    final front = math.min(_front, targets.length);
    final t = front < targets.length ? targets[front] : null;
    String money(int minor) => formatMoney(minor, currency, l10n.localeName);

    final list = _wheel(context, count, front, money);
    Widget page(Widget figure, Widget controls) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        figure,
        const SizedBox(height: 20),
        Material(
          color: theme.colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(28),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              list,
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: Material(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(22),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: controls,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (t == null) {
      return page(
        _Figure(
          amount: money(0),
          note: l10n.goalsPick,
          percent: 0,
          color: theme.colorScheme.outline,
        ),
        Semantics(
          identifier: SemanticsIds.budgetsNewTargetButton,
          child: FilledButton(
            onPressed: () => _new(context),
            child: Text(l10n.budgetsNewTarget),
          ),
        ),
      );
    }
    return TargetSaver(
      target: t,
      color: stackFill(front),
      onFill: false,
      builder: (context, adding, controls) => page(
        _Figure(
          amount: money(t.remainingMinor + adding),
          note: [
            if (t.limitMinor > 0) l10n.targetOf(money(t.limitMinor)),
            targetNote(l10n, t, adding, currency),
          ].join('\n'),
          percent: targetProgressPercent(
            t.remainingMinor + adding,
            t.limitMinor,
          ),
          color: stackFill(front),
        ),
        controls,
      ),
    );
  }

  Widget _wheel(
    BuildContext context,
    int count,
    int front,
    String Function(int) money,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final row = 40 + MediaQuery.textScalerOf(context).scale(14);
    // Two rows fade out above and below the middle.
    const around = 2;
    String name(int i) => i % count == widget.targets.length
        ? l10n.budgetsNewTarget
        : widget.targets[i % count].name;

    return OrbitTurn(
      key: _list,
      count: count,
      axis: Axis.vertical,
      step: row,
      front: front,
      onFront: (i) => setState(() => _front = i),
      builder: (context, at, go) => Semantics(
        container: true,
        explicitChildNodes: true,
        identifier: SemanticsIds.goalsWheel,
        value: name(front),
        increasedValue: name(front + 1),
        decreasedValue: name(front - 1 + count),
        onIncrease: () => go((front + 1) % count),
        onDecrease: () => go((front - 1 + count) % count),
        child: SizedBox(
          height: row * (2 * around + 1) + 16,
          child: Stack(
            children: [
              Positioned(
                left: 8,
                right: 8,
                top: 8 + row * around,
                height: row,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              for (var i = 0; i < count; i++)
                if (orbitOffset(i, at, count) case final d
                    when d.abs() < around + 0.6)
                  Positioned(
                    key: ValueKey(
                      i == widget.targets.length
                          ? 'new'
                          : widget.targets[i].key,
                    ),
                    left: 8,
                    right: 8,
                    top: 8 + row * (d + around),
                    height: row,
                    child: Opacity(
                      opacity: (1 - d.abs() * 0.36).clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: 1 - d.abs() * 0.06,
                        child: _WheelRow(
                          target: i == widget.targets.length
                              ? null
                              : widget.targets[i],
                          front: i == front,
                          amount: i == widget.targets.length
                              ? null
                              : money(widget.targets[i].remainingMinor),
                          onTap: () => go(i),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WheelRow extends StatelessWidget {
  const _WheelRow({
    required this.target,
    required this.front,
    required this.amount,
    required this.onTap,
  });

  /// Null is the place of a new goal.
  final Envelope? target;
  final bool front;
  final String? amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final t = target;
    return MergeSemantics(
      child: Semantics(
        identifier: '${SemanticsIds.budgetsItem}.${t?.key ?? 'new'}',
        button: true,
        selected: front,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              spacing: 12,
              children: [
                Icon(
                  t == null ? Icons.add_circle : targetIcon(t.name),
                  size: 22,
                  color: colors.onSurface,
                ),
                Expanded(
                  child: Text(
                    t?.name ?? AppLocalizations.of(context).budgetsNewTarget,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: front
                        ? theme.textTheme.titleMedium
                        : theme.textTheme.bodyLarge,
                  ),
                ),
                if (amount != null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(amount!, style: theme.textTheme.titleSmall),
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

class _Figure extends StatelessWidget {
  const _Figure({
    required this.amount,
    required this.note,
    required this.percent,
    required this.color,
  });

  final String amount;
  final String note;
  final int percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Row(
      spacing: 16,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: RollingText(
                  amount,
                  style: theme.textTheme.displaySmall!.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                note,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Semantics(
          label: l10n.budgetProgress(percent),
          child: TweenAnimationBuilder(
            tween: Tween<double>(end: percent.toDouble()),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            builder: (context, p, _) => CustomPaint(
              size: const Size.square(96),
              painter: _Dots(
                p.round(),
                color,
                theme.colorScheme.outlineVariant,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A hundred dots, one per percent.
class _Dots extends CustomPainter {
  const _Dots(this.filled, this.on, this.off);

  final int filled;
  final Color on;
  final Color off;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / 10;
    final (lit, dim) = (Paint()..color = on, Paint()..color = off);
    for (var i = 0; i < 100; i++) {
      canvas.drawCircle(
        Offset((i % 10 + 0.5) * step, (i ~/ 10 + 0.5) * step),
        step * 0.36,
        i < filled ? lit : dim,
      );
    }
  }

  @override
  bool shouldRepaint(_Dots old) =>
      old.filled != filled || old.on != on || old.off != off;
}
