import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/presentation/session_controller.dart';
import '../money/data/money_repository.dart';
import '../setup/presentation/setup_controller.dart';
import 'activity_record.dart';
import 'journal.dart';
import 'money_view.dart';

export 'activity_record.dart';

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

/// What the server accepted since sign-in: the Add screen reads its last
/// record to preselect a place, and the tour counts it. The lists read
/// [serverActivityProvider].
class SessionActivity extends Notifier<List<ActivityRecord>> {
  @override
  List<ActivityRecord> build() {
    ref.watch(sessionControllerProvider.select((s) => s.value?.id));
    return const [];
  }

  void add(ActivityRecord record) => state = [...state, record];
}

final sessionActivityProvider =
    NotifierProvider<SessionActivity, List<ActivityRecord>>(
      SessionActivity.new,
    );

/// The user whose money is on the server, or null: signed out, still in
/// setup, or a demo on sample data, which never calls the server (D-75).
final serverUserProvider = Provider<String?>((ref) {
  final me = ref.watch(sessionControllerProvider.select((s) => s.value));
  if (me == null || !me.isOnboarded || ref.watch(sampleDataProvider)) {
    return null;
  }
  return me.id;
});

/// The server's money for one user. Keyed by user id: a rebuilt provider
/// keeps its previous value, which must never be another user's data.
/// Auto-disposed once nothing watches it (signed out), so signing in again
/// loads fresh. Refresh with `ref.invalidate(serverMoneyProvider)`; the
/// previous value stays readable while it reloads and after it fails.
final serverMoneyProvider = FutureProvider.autoDispose
    .family<MoneyView, String>(
      (ref, userId) => ref.watch(moneyRepositoryProvider).load(),
      // The tab shell offers a retry; no silent retries behind it.
      retry: (_, _) => null,
    );

/// The server's journals as activity rows for one user, named from the
/// money view it follows: a reload of the money reloads these too. Same
/// keying and disposal as [serverMoneyProvider]; the previous value stays
/// readable while it reloads.
final serverActivityProvider = FutureProvider.autoDispose
    .family<List<ActivityRecord>, String>((ref, userId) async {
      final view = await ref.watch(serverMoneyProvider(userId).future);
      return ref.watch(moneyRepositoryProvider).history(view);
    }, retry: (_, _) => null);

/// The load state for the tab shell; always data outside server mode.
final moneyLoadProvider = Provider<AsyncValue<MoneyView>>((ref) {
  final user = ref.watch(serverUserProvider);
  return user == null
      ? AsyncData(ref.watch(moneyViewProvider))
      : ref.watch(serverMoneyProvider(user));
});

/// The money loaded but the history never did: the lists would say there is
/// nothing, so the shell shows its reload banner. Its retry reloads both.
final historyFailedProvider = Provider<bool>((ref) {
  final user = ref.watch(serverUserProvider);
  if (user == null) return false;
  final history = ref.watch(serverActivityProvider(user));
  return history.hasError && !history.hasValue;
});

/// The one place the money screens read from. The sample and a draft in
/// setup fold the in-memory journal; server data never does, or a recorded
/// move would count twice once the server has it.
final moneyViewProvider = Provider<MoneyView>((ref) {
  final user = ref.watch(serverUserProvider);
  if (user != null) {
    return ref.watch(serverMoneyProvider(user)).value ?? MoneyView.empty;
  }
  return ref
      .watch(journalProvider)
      .fold(
        ref.watch(sampleDataProvider)
            ? sampleMoneyView
            : MoneyView.fromDraft(ref.watch(setupControllerProvider)),
        applyEntry,
      );
});
