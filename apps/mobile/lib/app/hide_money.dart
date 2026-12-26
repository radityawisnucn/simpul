import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/setup/domain/money.dart';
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
