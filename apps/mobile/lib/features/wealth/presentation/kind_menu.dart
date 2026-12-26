import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/locale_controller.dart' show localeStorageProvider;
import '../../../core/design/check_card.dart';
import '../../../core/design/select_field.dart' show menuShape;
import '../../../core/design/sheet.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/money_kind.dart';

/// The kinds left out on one screen (`wallet` or `net`), kept on the device.
class HiddenKinds extends Notifier<Set<MoneyKind>> {
  HiddenKinds(this.screen);

  final String screen;
  var _touched = false;

  String get _key => 'hidden_kinds_$screen';

  @override
  Set<MoneyKind> build() {
    _load();
    return const {};
  }

  Future<void> _load() async {
    try {
      final saved = await ref.read(localeStorageProvider).read(key: _key);
      if (saved == null || _touched || !ref.mounted) return;
      final names = saved.split(',');
      state = {
        for (final k in MoneyKind.values)
          if (names.contains(k.name)) k,
      };
    } on Object {
      // Unreadable storage: everything shows.
    }
  }

  Future<void> set(Set<MoneyKind> hidden) async {
    _touched = true;
    state = hidden;
    try {
      await ref
          .read(localeStorageProvider)
          .write(key: _key, value: hidden.map((k) => k.name).join(','));
    } on Object {
      // The pick still holds for this session.
    }
  }
}

final hiddenKindsProvider =
    NotifierProvider.family<HiddenKinds, Set<MoneyKind>, String>(
      HiddenKinds.new,
    );

String kindLabel(AppLocalizations l10n, MoneyKind k) => switch (k) {
  MoneyKind.bank => l10n.walletTypeBank,
  MoneyKind.ewallet => l10n.walletTypeEwallet,
  MoneyKind.cash => l10n.walletTypeCash,
  MoneyKind.stock => l10n.wealthClassStock,
  MoneyKind.crypto => l10n.wealthClassCrypto,
  MoneyKind.fund => l10n.wealthClassFund,
  MoneyKind.gold => l10n.wealthClassGold,
  MoneyKind.deposit => l10n.wealthClassDeposit,
  MoneyKind.debt => l10n.wealthClassDebt,
};

/// What a filter shows, as a line under the figure; null for everything.
String? kindsNote(
  AppLocalizations l10n,
  Set<MoneyKind> hidden,
  Set<MoneyKind> held,
) => switch (KindPreset.of(hidden, held)) {
  KindPreset.all => null,
  KindPreset.cash => l10n.kindsCashOnly,
  KindPreset.investments => l10n.kindsInvestmentsOnly,
  KindPreset.custom => l10n.kindsWithout(
    [
      for (final k in held)
        if (hidden.contains(k)) kindLabel(l10n, k),
    ].join(', '),
  ),
};

/// A title that drops down what to count: everything, cash, investments, or a
/// choice of one's own in a sheet (ADR-0042).
class KindMenu extends ConsumerWidget {
  const KindMenu({
    super.key,
    required this.id,
    required this.screen,
    required this.title,
    required this.style,
    required this.held,
    this.other,
  });

  /// Under a line, something that is no kind of money: a tap on it, and on a
  /// kind again.
  final ({String label, String detail, bool on, ValueChanged<bool> onPick})?
  other;

  /// Semantics identifier; the entries are `<id>.<preset>`, the boxes in the
  /// sheet `<id>.<kind>`.
  final String id;
  final String screen;
  final String title;
  final TextStyle style;
  final Set<MoneyKind> held;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final now = KindPreset.of(ref.watch(hiddenKindsProvider(screen)), held);
    final aside = other;
    bool picked(KindPreset? p) =>
        aside != null && aside.on ? p == null : p == now;
    // With one of the two there is nothing to choose between.
    final both = held.any((k) => k.isWallet) && held.any((k) => k.isInvestment);

    PopupMenuItem<KindPreset?> entry(
      KindPreset? p,
      String label, [
      String? detail,
    ]) => PopupMenuItem(
      value: p,
      onTap: p == null ? () => aside!.onPick(true) : null,
      height: 60,
      child: Semantics(
        identifier: '$id.${p?.name ?? 'other'}',
        selected: picked(p),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.bodyLarge),
                  if (detail != null)
                    Text(
                      detail,
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            if (picked(p)) const Icon(Icons.check, size: 20),
          ],
        ),
      ),
    );

    final label = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Flexible(child: Text(title, style: style)),
          if (held.length > 1 || aside != null)
            Icon(Icons.expand_more, color: colors.onSurfaceVariant),
        ],
      ),
    );
    if (held.length < 2 && aside == null) {
      return Semantics(identifier: id, child: label);
    }
    return Semantics(
      identifier: id,
      hint: l10n.kindsHint,
      child: PopupMenuButton<KindPreset?>(
        tooltip: l10n.kindsHint,
        position: PopupMenuPosition.under,
        color: colors.surface,
        shape: menuShape,
        borderRadius: BorderRadius.circular(12),
        constraints: const BoxConstraints(minWidth: 240, maxWidth: 300),
        // The entry aside has no value: it acts by its own tap.
        onSelected: (p) {
          if (aside != null && aside.on) aside.onPick(false);
          if (p == KindPreset.custom) {
            showSimpulSheet<void>(
              context,
              (_) => _KindsSheet(id: id, screen: screen, held: held),
            );
          } else {
            ref.read(hiddenKindsProvider(screen).notifier).set(p!.hidden);
          }
        },
        itemBuilder: (context) => [
          entry(KindPreset.all, l10n.kindsAll),
          if (both) ...[
            entry(KindPreset.cash, l10n.kindsCash, l10n.kindsCashDetail),
            entry(
              KindPreset.investments,
              l10n.kindsInvestments,
              l10n.kindsInvestmentsDetail,
            ),
          ],
          if (held.length > 1)
            entry(KindPreset.custom, l10n.kindsCustom, l10n.kindsCustomDetail),
          if (aside != null) ...[
            const PopupMenuDivider(),
            entry(null, aside.label, aside.detail),
          ],
        ],
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: label,
          ),
        ),
      ),
    );
  }
}

/// A box per kind. The last one shown cannot be left out.
class _KindsSheet extends ConsumerWidget {
  const _KindsSheet({
    required this.id,
    required this.screen,
    required this.held,
  });

  final String id;
  final String screen;
  final Set<MoneyKind> held;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hidden = ref.watch(hiddenKindsProvider(screen)).intersection(held);
    return SheetBody(
      header: SheetHeader(
        closeId: '$id.close',
        onClose: () => Navigator.pop(context),
        middle: Text(
          l10n.kindsHint,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      children: [
        CheckCard(
          rows: [
            for (final k in held)
              (
                id: '$id.${k.name}',
                label: kindLabel(l10n, k),
                on: !hidden.contains(k),
                onTap: hidden.contains(k) || hidden.length + 1 < held.length
                    ? () => ref
                          .read(hiddenKindsProvider(screen).notifier)
                          .set(
                            // Only what is held: a preset hides more.
                            hidden.contains(k)
                                ? ({...hidden}..remove(k))
                                : {...hidden, k},
                          )
                    : null,
              ),
          ],
        ),
      ],
    );
  }
}
