import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/notched_card.dart';
import '../../../core/design/ticket_deck.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/member_card.dart';
import 'barcode_painter.dart';
import 'card_face.dart' show cardInk, monogram;
import 'cards_controller.dart';

/// The member cards as tickets, like the goals (ADR-0044): the front one shows
/// its code, ready to scan. The last one is a new card.
class MemberDeck extends ConsumerStatefulWidget {
  const MemberDeck({super.key});

  @override
  ConsumerState<MemberDeck> createState() => _MemberDeckState();
}

class _MemberDeckState extends ConsumerState<MemberDeck> {
  var _front = 0;
  final _turn = GlobalKey<OrbitTurnState>();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final async = ref.watch(cardsProvider);
    final state = async.value;
    Widget retry(String id) => Semantics(
      identifier: id,
      child: TextButton(
        onPressed: () => ref.read(cardsProvider.notifier).refresh(),
        child: Text(l10n.cardsRetry),
      ),
    );
    if (state == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: async.hasError
              ? Column(
                  children: [
                    Text(l10n.cardsLoadFailed, textAlign: TextAlign.center),
                    retry(SemanticsIds.cardsRetryButton),
                  ],
                )
              : Semantics(
                  label: l10n.cardsLoading,
                  child: const CircularProgressIndicator(),
                ),
        ),
      );
    }

    final cards = state.cards;
    final count = cards.length + 1;
    // A card that was deleted takes the last place with it.
    final front = math.min(_front, cards.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.offline)
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.cardsOffline,
                  style: theme.textTheme.bodySmall,
                ),
              ),
              retry(SemanticsIds.cardsOfflineRetryButton),
            ],
          ),
        TicketDeck(
          turn: _turn,
          count: count,
          front: front,
          onFront: (i) => setState(() => _front = i),
          keyOf: (i) => i == cards.length ? 'new' : cards[i].id,
          builder: (context, i, go) => i == cards.length
              ? NewTicket(
                  id: SemanticsIds.walletMemberAddButton,
                  label: l10n.cardsAdd,
                  hint: l10n.memberMenuDetail,
                  onTap: () => i == front ? context.push('/cards/new') : go(i),
                )
              : MergeSemantics(
                  child: Semantics(
                    identifier:
                        '${SemanticsIds.walletMemberItem}.${cards[i].id}',
                    button: true,
                    selected: i == front,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => i == front
                          ? context.push('/cards/${cards[i].id}')
                          : go(i),
                      child: MemberTicket(card: cards[i]),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 16),
        StepArrows(
          count: count,
          at: front,
          onStep: (by) => _turn.currentState?.go((front + by) % count),
          previousId: SemanticsIds.walletMemberPreviousButton,
          nextId: SemanticsIds.walletMemberNextButton,
          previousLabel: l10n.memberPrevious,
          nextLabel: l10n.memberNext,
        ),
      ],
    );
  }
}

/// One card as a ticket: whose it is, the code on white, and its number on the
/// stub.
class MemberTicket extends StatelessWidget {
  const MemberTicket({super.key, required this.card});

  final MemberCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final ink = cardInk(card.color);
    final stub = ticketStubHeight(context);
    final drawable = validateCardNumber(card.number, card.format) == null;
    return ClipPath(
      clipper: TicketClipper(stub),
      child: ColoredBox(
        color: card.color,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      spacing: 10,
                      children: [
                        ExcludeSemantics(
                          child: CircleAvatar(
                            radius: 18,
                            backgroundColor: Palet.putih,
                            child: Text(
                              monogram(card.name),
                              textScaler: TextScaler.noScaling,
                              style: text.labelMedium!.copyWith(
                                color: Palet.amethyst800,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                card.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleLarge!.copyWith(color: ink),
                              ),
                              if (card.note != null)
                                Text(
                                  card.note!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.bodySmall!.copyWith(color: ink),
                                ),
                            ],
                          ),
                        ),
                        if (card.favorite)
                          Icon(
                            Icons.star_rounded,
                            size: 22,
                            color: ink,
                            semanticLabel: l10n.cardsFavorite,
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      // Dark bars on white in both themes: that is what
                      // scanners read.
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Palet.putih,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Center(
                            child: drawable
                                ? card.format == CodeFormat.qr
                                      ? FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: BarcodeView(card: card),
                                        )
                                      : BarcodeView(card: card, height: 130)
                                : Text(
                                    l10n.cardsCodeUnavailable,
                                    textAlign: TextAlign.center,
                                    style: text.bodyMedium!.copyWith(
                                      color: Palet.tinta,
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: CustomPaint(
                size: const Size(double.infinity, 0),
                painter: DashedPainter(ink.withValues(alpha: 0.5)),
              ),
            ),
            SizedBox(
              height: stub,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      card.displayNumber,
                      style: text.titleMedium!.copyWith(color: ink),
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
