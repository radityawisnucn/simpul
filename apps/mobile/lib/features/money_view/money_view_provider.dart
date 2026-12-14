import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/presentation/session_controller.dart';
import '../setup/presentation/setup_controller.dart';
import 'money_view.dart';

/// True after a demo user picked the sample data; another user starts over.
class SampleData extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(sessionControllerProvider.select((s) => s.value?.id));
    return false;
  }

  void use() => state = true;
}

final sampleDataProvider = NotifierProvider<SampleData, bool>(SampleData.new);

/// The one place Home and Wallet read from; the API replaces it later.
final moneyViewProvider = Provider<MoneyView>(
  (ref) => ref.watch(sampleDataProvider)
      ? sampleMoneyView
      : MoneyView.fromDraft(ref.watch(setupControllerProvider)),
);
