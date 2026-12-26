import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/setup/domain/money.dart';
import '../l10n/gen/app_localizations.dart';
import 'locale_controller.dart' show localeStorageProvider;

/// Whether amounts are hidden (ADR-0047), kept on the device. `formatMoney`
/// reads the flag this sets; [rebuildAll] then writes every amount again.
class HideMoney extends Notifier<bool> {
  static const _key = 'hide_money';
  var _touched = false;

  @override
  bool build() {
    _load();
    return moneyHidden = false;
  }

  Future<void> _load() async {
    try {
      final saved = await ref.read(localeStorageProvider).read(key: _key);
      if (saved == null || _touched || !ref.mounted) return;
      state = moneyHidden = true;
    } on Object {
      // Unreadable storage: amounts show, as on a new device.
    }
  }

  Future<void> toggle() async {
    _touched = true;
    state = moneyHidden = !state;
    try {
      final storage = ref.read(localeStorageProvider);
      if (state) {
        await storage.write(key: _key, value: 'true');
      } else {
        await storage.delete(key: _key);
      }
    } on Object {
      // The choice still holds for this session.
    }
  }
}

final hideMoneyProvider = NotifierProvider<HideMoney, bool>(HideMoney.new);

/// Marks everything under [context] to be built again.
void rebuildAll(BuildContext context) {
  void visit(Element e) {
    e.markNeedsBuild();
    e.visitChildren(visit);
  }

  (context as Element).visitChildren(visit);
}

/// The eye beside a total (ADR-0049).
class HideMoneyButton extends ConsumerWidget {
  const HideMoneyButton({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hidden = ref.watch(hideMoneyProvider);
    return Semantics(
      identifier: id,
      child: IconButton(
        tooltip: hidden ? l10n.amountsShow : l10n.amountsHide,
        icon: Icon(
          hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        ),
        iconSize: 20,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        constraints: const BoxConstraints.tightFor(width: 44, height: 44),
        onPressed: ref.read(hideMoneyProvider.notifier).toggle,
      ),
    );
  }
}
