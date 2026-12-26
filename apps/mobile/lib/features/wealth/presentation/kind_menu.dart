import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/locale_controller.dart' show localeStorageProvider;
import '../../../core/design/select_field.dart' show menuShape;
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

  /// Leaves [k] out, or counts it again.
  Future<void> toggle(MoneyKind k) =>
      set(state.contains(k) ? ({...state}..remove(k)) : {...state, k});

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

/// A title that drops down what to count. It stays open while kinds are
/// ticked, and the last one shown cannot be left out.
class KindMenu extends ConsumerWidget {
  const KindMenu({
    super.key,
    required this.id,
    required this.screen,
    required this.title,
    required this.style,
    required this.held,
  });

  /// Semantics identifier; the entries are `<id>.<kind>`, `.all`, `.money`.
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
    final hidden = ref.watch(hiddenKindsProvider(screen)).intersection(held);
    final kinds = ref.read(hiddenKindsProvider(screen).notifier);
    final others = {
      for (final k in held)
        if (!k.isWallet) k,
    };

    Widget entry(
      String key,
      String label,
      bool on,
      VoidCallback? tap, {
      bool box = true,
    }) => Semantics(
      identifier: '$id.$key',
      checked: on,
      child: MenuItemButton(
        closeOnActivate: !box,
        onPressed: tap,
        style: MenuItemButton.styleFrom(
          minimumSize: const Size(220, 48),
          foregroundColor: colors.onSurface,
          textStyle: theme.textTheme.bodyLarge,
        ),
        trailingIcon: Icon(
          box
              ? (on ? Icons.check_box : Icons.check_box_outline_blank)
              : (on ? Icons.check : null),
          size: 20,
          color: on && box ? colors.primary : colors.onSurfaceVariant,
        ),
        child: Text(label),
      ),
    );

    return MenuAnchor(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colors.surface),
        shape: const WidgetStatePropertyAll(menuShape),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: 6),
        ),
        maximumSize: const WidgetStatePropertyAll(Size(320, 460)),
      ),
      menuChildren: [
        entry(
          'all',
          l10n.kindsAll,
          hidden.isEmpty,
          () => kinds.set(const {}),
          box: false,
        ),
        if (others.isNotEmpty && others.length < held.length)
          entry(
            'money',
            l10n.kindsMoneyOnly,
            hidden.length == others.length && hidden.containsAll(others),
            () => kinds.set(others),
            box: false,
          ),
        const Divider(height: 9),
        for (final k in held)
          entry(
            k.name,
            kindLabel(l10n, k),
            !hidden.contains(k),
            hidden.contains(k) || hidden.length + 1 < held.length
                ? () => kinds.toggle(k)
                : null,
          ),
      ],
      builder: (context, menu, _) => Semantics(
        identifier: id,
        expanded: menu.isOpen,
        hint: l10n.kindsHint,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: held.length < 2
              ? null
              : () => menu.isOpen ? menu.close() : menu.open(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Flexible(child: Text(title, style: style)),
                if (held.length > 1)
                  Icon(Icons.expand_more, color: colors.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
