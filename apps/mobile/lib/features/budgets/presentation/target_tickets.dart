import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/color_stack.dart';
import '../../../core/design/ticket_deck.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view_provider.dart';
import 'goal_parts_list.dart';
import 'goal_ticket.dart';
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
        StepArrows(
          previousId: SemanticsIds.goalsPreviousButton,
          nextId: SemanticsIds.goalsNextButton,
          previousLabel: AppLocalizations.of(context).goalsPrevious,
          nextLabel: AppLocalizations.of(context).goalsNext,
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
    return Semantics(
      container: true,
      explicitChildNodes: true,
      identifier: SemanticsIds.goalsTickets,
      child: TicketDeck(
        turn: _deck,
        count: targets.length + 1,
        front: front,
        onFront: (i) => setState(() => _front = i),
        keyOf: (i) => i == targets.length ? 'new' : targets[i].key,
        builder: (context, i, go) => i == targets.length
            ? NewTicket(
                id: SemanticsIds.budgetsNewTargetButton,
                label: AppLocalizations.of(context).budgetsNewTarget,
                hint: AppLocalizations.of(context).targetNewHint,
                onTap: () => i == front ? context.push('/targets/new') : go(i),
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
