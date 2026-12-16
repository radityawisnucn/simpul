import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/presentation/session_controller.dart';
import '../setup/presentation/setup_controller.dart';
import 'journal.dart';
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

/// What was recorded since sign-in; another user starts empty.
class Journal extends Notifier<List<Entry>> {
  @override
  List<Entry> build() {
    ref.watch(sessionControllerProvider.select((s) => s.value?.id));
    return const [];
  }

  void add(Entry entry) => state = [...state, entry];
}

final journalProvider = NotifierProvider<Journal, List<Entry>>(Journal.new);

/// The one place the money screens read from; the API replaces it later.
final moneyViewProvider = Provider<MoneyView>(
  (ref) => ref
      .watch(journalProvider)
      .fold(
        ref.watch(sampleDataProvider)
            ? sampleMoneyView
            : MoneyView.fromDraft(ref.watch(setupControllerProvider)),
        applyEntry,
      ),
);
