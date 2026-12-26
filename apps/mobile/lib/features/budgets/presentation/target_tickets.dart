import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/color_stack.dart';
import '../../../core/design/notched_card.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view_provider.dart';
import 'goal_parts_list.dart';
import 'goal_ticket.dart';
import 'target_orbit.dart';
import 'target_saver.dart';

/// The goals as tickets side by side (ADR-0041): the one in the middle can be
/// saved into below, and lists its parts. The last one is a new goal.
class TargetTickets extends ConsumerStatefulWidget {
  const TargetTickets({super.key, required this.targets});

  final List<Envelope> targets;

  @override
  ConsumerState<TargetTickets> createState() => _TargetTicketsState();
}

class _TargetTicketsState extends ConsumerState<TargetTickets> {
  var _front = 0;

  /// The deck keeps its place when what is below changes with the goal.
  final _deck = GlobalKey<OrbitTurnState>();

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(moneyViewProvider.select((v) => v.currency));
    final targets = widget.targets;
    // A goal that was archived takes the last place with it.
    final front = math.min(_front, targets.length);
    final t = front < targets.length ? targets[front] : null;

    Widget page(int adding, List<Widget> below) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _tickets(context, front, adding, currency),
        const SizedBox(height: 16),
        _Steps(
          count: targets.length + 1,
          at: front,
          onStep: (by) =>
              _deck.currentState?.go((front + by) % (targets.length + 1)),
        ),
        ...below,
      ],
    );
    if (t == null) return page(0, const []);
    return TargetSaver(
      target: t,
      color: stackFill(front),
      onFill: false,
      builder: (context, adding, controls) => page(adding, [
        const SizedBox(height: 16),
        controls,
        const SizedBox(height: 8),
        GoalPartsList(
          target: t,
          color: stackFill(front),
          currency: currency,
          adding: adding,
          editable: ref.watch(serverUserProvider) != null,
        ),
      ]),
    );
  }

  Widget _tickets(
    BuildContext context,
    int front,
    int adding,
    String currency,
  ) {
    final targets = widget.targets;
    final count = targets.length + 1;
    // Large text needs a taller ticket.
    final height = 400 + 200 * (MediaQuery.textScalerOf(context).scale(1) - 1);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      identifier: SemanticsIds.goalsTickets,
      child: LayoutBuilder(
        builder: (context, box) {
          final width = math.min(box.maxWidth * 0.78, 320.0);
          return OrbitTurn(
            key: _deck,
            count: count,
            axis: Axis.horizontal,
            step: width,
            front: front,
            onFront: (i) => setState(() => _front = i),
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
                        key: ValueKey(
                          i == targets.length ? 'new' : targets[i].key,
                        ),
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
                              child: i == targets.length
                                  ? _NewTicket(
                                      onTap: () => i == front
                                          ? context.push('/targets/new')
                                          : go(i),
                                    )
                                  : _ticket(
                                      context,
                                      i,
                                      i == front,
                                      i == front ? adding : 0,
                                      currency,
                                      go,
                                    ),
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
      ),
    );
  }

  Widget _ticket(
    BuildContext context,
    int i,
    bool front,
    int adding,
    String currency,
    ValueChanged<int> go,
  ) {
    final t = widget.targets[i];
    return MergeSemantics(
      child: Semantics(
        identifier: '${SemanticsIds.budgetsItem}.${t.key}',
        button: true,
        selected: front,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => front
              ? context.go('/goals/${Uri.encodeComponent(t.key)}')
              : go(i),
          child: GoalTicket(
            target: t,
            color: stackFill(i),
            currency: currency,
            adding: adding,
            opens: true,
          ),
        ),
      ),
    );
  }
}

class _NewTicket extends StatelessWidget {
  const _NewTicket({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      container: true,
      identifier: SemanticsIds.budgetsNewTargetButton,
      button: true,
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
                    l10n.budgetsNewTarget,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                  Text(
                    l10n.targetNewHint,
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
    );
  }
}

/// The arrows under the deck, and where in it the front ticket is.
class _Steps extends StatelessWidget {
  const _Steps({required this.count, required this.at, required this.onStep});

  final int count;
  final int at;
  final ValueChanged<int> onStep;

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
        arrow(
          SemanticsIds.goalsPreviousButton,
          Icons.chevron_left,
          l10n.goalsPrevious,
          -1,
        ),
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
        arrow(
          SemanticsIds.goalsNextButton,
          Icons.chevron_right,
          l10n.goalsNext,
          1,
        ),
      ],
    );
  }
}
