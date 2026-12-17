import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'card_face.dart';
import 'cards_controller.dart';

/// S60: the member cards, stacked, favourites first.
class CardsScreen extends ConsumerWidget {
  const CardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final cards = ref.watch(cardsProvider);
    void add() => context.push('/cards/new');

    return SimpulPage(
      compact: true,
      title: l10n.moreCards,
      backId: SemanticsIds.cardsBackButton,
      onBack: () => context.canPop() ? context.pop() : context.go('/more'),
      trailing: cards.isEmpty
          ? null
          : Semantics(
              identifier: SemanticsIds.cardsAddButton,
              child: IconButton.filled(
                icon: const Icon(Icons.add),
                tooltip: l10n.cardsAdd,
                style: cardsRoundButtonStyle(context),
                onPressed: add,
              ),
            ),
      actions: [
        if (cards.isEmpty)
          Semantics(
            identifier: SemanticsIds.cardsEmptyAddButton,
            child: FilledButton(onPressed: add, child: Text(l10n.cardsAdd)),
          )
        else
          Text(l10n.cardsFooter, textAlign: TextAlign.center, style: muted),
      ],
      children: [
        if (cards.isEmpty)
          Semantics(
            identifier: SemanticsIds.cardsEmptyText,
            container: true,
            child: SimpulCard(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        Icons.credit_card_outlined,
                        size: 32,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    Text(
                      l10n.cardsEmptyTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                    Text(
                      l10n.cardsEmptyBody,
                      style: theme.textTheme.bodyLarge!.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          CardStack(
            cards: [
              for (final card in cards)
                (
                  id: '${SemanticsIds.cardsCardItem}.${card.id}',
                  card: card,
                  onTap: () => context.push('/cards/${card.id}'),
                ),
            ],
          ),
      ],
    );
  }
}
