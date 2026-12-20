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
    final async = ref.watch(cardsProvider);
    // The previous list stays while a reload runs or fails.
    final state = async.value;
    final cards = state?.cards ?? const [];
    void add() => context.push('/cards/new');
    void retry() => ref.read(cardsProvider.notifier).refresh();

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
        if (state != null && cards.isEmpty)
          Semantics(
            identifier: SemanticsIds.cardsEmptyAddButton,
            child: FilledButton(onPressed: add, child: Text(l10n.cardsAdd)),
          )
        else if (cards.isNotEmpty)
          Text(l10n.cardsFooter, textAlign: TextAlign.center, style: muted),
      ],
      children: [
        if (state == null && async.hasError)
          _Notice(
            id: SemanticsIds.cardsErrorText,
            message: l10n.cardsLoadFailed,
            retryId: SemanticsIds.cardsRetryButton,
            onRetry: retry,
          )
        else if (state == null)
          Semantics(
            identifier: SemanticsIds.cardsLoadingIndicator,
            container: true,
            liveRegion: true,
            label: l10n.cardsLoading,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Column(
                spacing: 12,
                children: [
                  const ExcludeSemantics(child: CircularProgressIndicator()),
                  ExcludeSemantics(
                    child: Text(l10n.cardsLoading, style: muted),
                  ),
                ],
              ),
            ),
          )
        else ...[
          if (state.offline)
            _Notice(
              id: SemanticsIds.cardsOfflineText,
              message: l10n.cardsOffline,
              retryId: SemanticsIds.cardsOfflineRetryButton,
              onRetry: retry,
            ),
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
      ],
    );
  }
}

/// A line of text with a retry beside it, for a failed load and for the
/// saved-copy notice.
class _Notice extends StatelessWidget {
  const _Notice({
    required this.id,
    required this.message,
    required this.retryId,
    required this.onRetry,
  });

  final String id;
  final String message;
  final String retryId;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SimpulCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Semantics(
                identifier: id,
                container: true,
                liveRegion: true,
                child: Text(message, style: theme.textTheme.bodyMedium),
              ),
              Semantics(
                identifier: retryId,
                child: OutlinedButton(
                  onPressed: onRetry,
                  child: Text(AppLocalizations.of(context).cardsRetry),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
