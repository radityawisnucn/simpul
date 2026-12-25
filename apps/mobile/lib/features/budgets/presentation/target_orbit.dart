import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/color_stack.dart';
import '../../../core/design/rolling_text.dart';
import '../../../core/design/tokens.dart';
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
class _Turn extends StatefulWidget {
  const _Turn({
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
  State<_Turn> createState() => _TurnState();
}

class _TurnState extends State<_Turn> with SingleTickerProviderStateMixin {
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

  void _go(int i) {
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
        builder: (context, _) => widget.builder(context, _at.value, _go),
      ),
    );
  }
}

void _new(BuildContext context) => context.push('/targets/new');

/// The goals as cards standing in a ring: the front one can be saved into,
/// the others come forward with a drag or a tap (ADR-0028).
class TargetRing extends ConsumerStatefulWidget {
  const TargetRing({super.key, required this.targets});

  final List<Envelope> targets;

  @override
  ConsumerState<TargetRing> createState() => _TargetRingState();
}

class _TargetRingState extends ConsumerState<TargetRing> {
  var _front = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currency = ref.watch(moneyViewProvider.select((v) => v.currency));
    final targets = widget.targets;
    // The last place is for a new goal.
    final count = targets.length + 1;
    // Large text needs a taller card.
    final height = 372 + 150 * (MediaQuery.textScalerOf(context).scale(1) - 1);
    const depth = 76.0;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      identifier: SemanticsIds.goalsRing,
      child: LayoutBuilder(
        builder: (context, box) {
          final width = math.min(box.maxWidth * 0.68, 280.0);
          return _Turn(
            count: count,
            axis: Axis.horizontal,
            step: width * 0.75,
            front: _front,
            onFront: (i) => setState(() => _front = i),
            builder: (context, at, go) {
              final order = [for (var i = 0; i < count; i++) i]
                ..sort(
                  (a, b) => orbitOffset(
                    b,
                    at,
                    count,
                  ).abs().compareTo(orbitOffset(a, at, count).abs()),
                );
              return SizedBox(
                // All of it takes a tap, not only the front card's width.
                width: box.maxWidth,
                height: height + depth,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  children: [
                    for (final i in order)
                      _placed(
                        i,
                        orbitOffset(i, at, count) / count * 2 * math.pi,
                        box.maxWidth,
                        depth,
                        SizedBox(
                          width: width,
                          height: height,
                          child: i == targets.length
                              ? _NewCard(
                                  onTap: () =>
                                      i == _front ? _new(context) : go(i),
                                )
                              : _RingCard(
                                  target: targets[i],
                                  color: stackFill(i),
                                  currency: currency,
                                  front: i == _front,
                                  onTap: () => i == _front
                                      ? context.go(
                                          '/goals/${Uri.encodeComponent(targets[i].key)}',
                                        )
                                      : go(i),
                                  l10n: l10n,
                                ),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// [angle] 0 is the front. The back is higher up, smaller and turned away.
  Widget _placed(
    int i,
    double angle,
    double width,
    double depth,
    Widget child,
  ) {
    final near = (math.cos(angle) + 1) / 2;
    return KeyedSubtree(
      key: ValueKey(i == widget.targets.length ? 'new' : widget.targets[i].key),
      child: Transform.translate(
        offset: Offset(math.sin(angle) * width * 0.36, -depth * (1 - near)),
        child: Transform.rotate(
          angle: math.sin(angle) * 0.09,
          child: Transform.scale(
            scale: 0.8 + 0.2 * near,
            alignment: Alignment.topCenter,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _RingCard extends StatelessWidget {
  const _RingCard({
    required this.target,
    required this.color,
    required this.currency,
    required this.front,
    required this.onTap,
    required this.l10n,
  });

  final Envelope target;
  final Color color;
  final String currency;
  final bool front;
  final VoidCallback onTap;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final t = target;
    const ink = Palet.putih;
    final soft = ink.withValues(alpha: 0.82);
    String money(int minor) => formatMoney(minor, currency, l10n.localeName);

    return TargetSaver(
      target: t,
      color: color,
      compact: true,
      builder: (context, adding, controls) => Material(
        color: color,
        elevation: 3,
        shadowColor: Colors.black38,
        borderRadius: BorderRadius.circular(26),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: MergeSemantics(
                child: Semantics(
                  identifier: '${SemanticsIds.budgetsItem}.${t.key}',
                  button: true,
                  selected: front,
                  child: InkWell(
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleLarge!.copyWith(color: ink),
                          ),
                          Text(
                            targetNote(l10n, t, adding, currency),
                            style: text.bodySmall!.copyWith(color: soft),
                          ),
                          Expanded(
                            child: Center(
                              child: FittedBox(
                                child: TargetBadge(t.name, size: 116),
                              ),
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: RollingText(
                              money(t.remainingMinor + adding),
                              style: text.headlineMedium!.copyWith(
                                color: ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (t.limitMinor > 0)
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                l10n.targetOf(money(t.limitMinor)),
                                style: text.bodySmall!.copyWith(color: soft),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Drawn on every card, but only the front one can be saved into:
            // on the others a tap here brings the card forward.
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: front ? null : onTap,
              child: IgnorePointer(
                ignoring: !front,
                child: ExcludeFocus(
                  excluding: !front,
                  child: ExcludeSemantics(
                    excluding: !front,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                      child: controls,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewCard extends StatelessWidget {
  const _NewCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      container: true,
      identifier: SemanticsIds.budgetsNewTargetButton,
      button: true,
      child: Material(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(26),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 12,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: colors.onSurface,
                foregroundColor: colors.surface,
                child: const Icon(Icons.add, size: 26),
              ),
              Text(
                AppLocalizations.of(context).budgetsNewTarget,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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

    return _Turn(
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
