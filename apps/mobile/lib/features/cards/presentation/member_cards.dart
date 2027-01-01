import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/motion.dart';
import '../../../app/locale_controller.dart' show localeStorageProvider;
import '../../../core/design/drop_menu.dart';
import '../../../core/design/loading.dart';
import '../../../core/design/notched_card.dart';
import '../../../core/design/select_field.dart' show MenuRow;
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/member_card.dart';
import 'card_deck.dart';
import 'card_face.dart';
import 'cards_controller.dart';

String cardCategoryLabel(AppLocalizations l10n, CardCategory c) => switch (c) {
  CardCategory.shopping => l10n.cardsCategoryShopping,
  CardCategory.food => l10n.cardsCategoryFood,
  CardCategory.sport => l10n.cardsCategorySport,
  CardCategory.fun => l10n.cardsCategoryFun,
  CardCategory.travel => l10n.cardsCategoryTravel,
  CardCategory.other => l10n.cardsCategoryOther,
};

/// Whether the cards are grouped by category, kept on the device.
class MemberGrouping extends Notifier<bool> {
  static const _key = 'member_grouped';
  var _touched = false;

  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    try {
      final saved = await ref.read(localeStorageProvider).read(key: _key);
      if (!_touched && ref.mounted) state = saved == 'true';
    } on Object {
      // Unreadable storage: one stack.
    }
  }

  Future<void> pick(bool grouped) async {
    _touched = true;
    state = grouped;
    try {
      await ref.read(localeStorageProvider).write(key: _key, value: '$grouped');
    } on Object {
      // The pick still holds for this session.
    }
  }
}

final memberGroupingProvider = NotifierProvider<MemberGrouping, bool>(
  MemberGrouping.new,
);

/// The member cards on Wallet: one stack, or a stack under the name of each
/// category (ADR-0045).
class MemberCards extends ConsumerWidget {
  const MemberCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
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
      if (async.isLoading) {
        return CardsLoading(
          onRetry: () => ref.read(cardsProvider.notifier).refresh(),
        );
      }
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            Text(l10n.cardsLoadFailed, textAlign: TextAlign.center),
            retry(SemanticsIds.cardsRetryButton),
          ],
        ),
      );
    }

    final cards = state.cards;
    final grouped = ref.watch(memberGroupingProvider);

    final grouping = Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Semantics(
        container: true,
        identifier: SemanticsIds.walletMemberGroupButton,
        child: DropMenu<bool>(
          tooltip: l10n.memberGrouping,
          onSelected: ref.read(memberGroupingProvider.notifier).pick,
          itemBuilder: (context) => [
            for (final (value, id, label) in [
              (false, 'stack', l10n.memberOneStack),
              (true, 'category', l10n.memberByCategory),
            ])
              PopupMenuItem(
                value: value,
                child: MenuRow(
                  id: '${SemanticsIds.walletMemberGroupItem}.$id',
                  label: label,
                  selected: value == grouped,
                ),
              ),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                const Icon(Icons.layers_outlined, size: 20),
                Text(
                  grouped ? l10n.memberByCategory : l10n.memberOneStack,
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final add = Semantics(
      container: true,
      identifier: SemanticsIds.walletMemberAddButton,
      button: true,
      child: PressScale(
        child: CustomPaint(
          foregroundPainter: DashedPainter(colors.outline, radius: 22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => context.push('/cards/new'),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  const Icon(Icons.add, size: 22),
                  Flexible(
                    child: Text(
                      l10n.cardsAdd,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.offline)
          Row(
            children: [
              Expanded(child: Text(l10n.cardsOffline, style: muted)),
              retry(SemanticsIds.cardsOfflineRetryButton),
            ],
          ),
        if (cards.isEmpty) ...[
          const MemberEmpty(),
          const SizedBox(height: 24),
          add,
        ] else
          MemberDeck(
            idPrefix: SemanticsIds.walletMemberItem,
            groups: grouped && cards.length > 1
                ? [
                    for (final category in CardCategory.values)
                      if ([
                            for (final c in cards)
                              if (c.category == category) c,
                          ]
                          case final group when group.isNotEmpty)
                        (
                          title: cardCategoryLabel(l10n, category),
                          cards: group,
                        ),
                  ]
                : [(title: null, cards: cards)],
            top: cards.length > 1 ? grouping : null,
            bottom: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: add,
            ),
          ),
      ],
    );
  }
}

/// A stack of cards to come.
class CardsLoading extends StatelessWidget {
  const CardsLoading({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Loading(
    id: SemanticsIds.cardsLoadingIndicator,
    label: AppLocalizations.of(context).cardsLoading,
    onRetry: onRetry,
    child: const Column(
      spacing: 6,
      children: [
        Bone(height: 56, radius: 20),
        Bone(height: 56, radius: 20),
        Bone(height: 180, radius: 20),
      ],
    ),
  );
}

/// What the view looks like with cards in it, faded, and what it is for.
class MemberEmpty extends StatelessWidget {
  const MemberEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget card(String name, int color, double height) => CardFace(
      data: (
        name: name,
        note: null,
        lastFour: '',
        favorite: false,
        color: colorOfHex(cardPalette[color]),
        design: CardDesign.plain,
      ),
      minHeight: height,
      stacked: true,
    );
    return Column(
      children: [
        const SizedBox(height: 16),
        ExcludeSemantics(
          child: Opacity(
            opacity: 0.45,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: Stack(
                children: [
                  card(l10n.cardsSampleShop, 1, 120),
                  Padding(
                    padding: const EdgeInsets.only(top: 52),
                    child: card(l10n.cardsSampleGym, 5, 120),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 104),
                    child: card(l10n.cardsSampleCafe, 2, 110),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.cardsEmptyTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.cardsEmptyBody,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
