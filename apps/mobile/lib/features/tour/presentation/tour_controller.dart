import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
import '../../auth/presentation/session_controller.dart';
import '../../bills/presentation/bills_controller.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view_provider.dart';
import '../data/tour_store.dart';
import '../domain/tour.dart';

class TourState {
  const TourState({
    required this.steps,
    this.index = 0,
    this.recording = false,
    this.recorded = false,
    this.recordedAtStart = 0,
  });

  final List<TourStep> steps;

  /// Past the last step is the summary.
  final int index;

  /// The user is on Add; the card waits and Add shows a hint.
  final bool recording;

  /// Something was saved on Add during this step.
  final bool recorded;
  final int recordedAtStart;

  TourStep? get step => index < steps.length ? steps[index] : null;
  bool get summary => index >= steps.length;

  TourState copyWith({
    int? index,
    bool? recording,
    bool? recorded,
    int? recordedAtStart,
  }) => TourState(
    steps: steps,
    index: index ?? this.index,
    recording: recording ?? this.recording,
    recorded: recorded ?? this.recorded,
    recordedAtStart: recordedAtStart ?? this.recordedAtStart,
  );
}

/// The three-step tour (FR-ONB-15). It never records anything itself
/// (ADR-0018 R4): "Record" only opens Add.
class TourController extends Notifier<TourState?> {
  String? _decidedFor;

  @override
  TourState? build() {
    ref.watch(sessionControllerProvider.select((s) => s.value?.id));
    _decidedFor = null;
    return null;
  }

  String? get _userId => ref.read(sessionControllerProvider).value?.id;

  List<TourStep> _steps() {
    final view = ref.read(moneyViewProvider);
    return tourStepsFor(
      hasWallets: view.wallets.isNotEmpty,
      hasBudgets: envelopesOf(view).isNotEmpty,
      hasTargets: envelopesOf(view).any((e) => e.target),
      hasBills:
          ref
              .read(billsProvider(ref.read(sessionUserProvider)))
              .value
              ?.bills
              .isNotEmpty ??
          false,
    );
  }

  int get _recordedCount =>
      ref.read(journalProvider).length +
      ref.read(sessionActivityProvider).length;

  /// Starts it for an onboarded user who has not seen it. Safe to call on
  /// every change: it decides once per user, and a store that fails means no
  /// tour rather than an error.
  Future<void> maybeStart() async {
    final me = ref.read(sessionControllerProvider).value;
    if (me == null || !me.isOnboarded || state != null) return;
    if (_decidedFor == me.id) return;
    // The Bills step needs to know whether there are bills; the overlay
    // calls this again when they arrive.
    final user = ref.read(sessionUserProvider);
    // So it does after a load that failed and is tried again.
    final bills = ref.read(billsProvider(user));
    if (bills.isLoading || bills.hasError && !bills.hasValue) return;
    final steps = _steps();
    if (steps.isEmpty) return;
    _decidedFor = me.id;
    try {
      if (await ref.read(tourStoreProvider).seen(me.id)) return;
    } on Object {
      return;
    }
    if (state == null && _userId == me.id) state = TourState(steps: steps);
  }

  /// From Settings: again, even if it was seen.
  void replay() {
    final steps = _steps();
    if (steps.isEmpty) return;
    state = TourState(steps: steps);
    _open(steps.first);
  }

  void next() {
    final s = state;
    if (s == null || s.summary) return;
    final index = s.index + 1;
    state = s.copyWith(index: index, recorded: false);
    _open(index < s.steps.length ? s.steps[index] : null);
  }

  void startRecording() {
    final s = state;
    if (s == null) return;
    state = s.copyWith(recording: true, recordedAtStart: _recordedCount);
    ref.read(routerProvider).push('/add');
  }

  void recordingEnded() {
    // Add can close as the whole app is torn down.
    if (!ref.mounted) return;
    final s = state;
    if (s == null || !s.recording) return;
    state = s.copyWith(
      recording: false,
      recorded: _recordedCount > s.recordedAtStart,
    );
  }

  Future<void> skip() => _end(home: state?.step != TourStep.record);

  Future<void> finish() => _end(home: true);

  Future<void> _end({required bool home}) async {
    final id = _userId;
    state = null;
    if (home) ref.read(routerProvider).go('/home');
    if (id == null) return;
    try {
      await ref.read(tourStoreProvider).markSeen(id);
    } on Object {
      // Not saved: the tour shows again next launch, which is harmless.
    }
  }

  String _firstTarget() {
    final goal = envelopesOf(
      ref.read(moneyViewProvider),
    ).where((e) => e.target).firstOrNull;
    return goal == null ? '/goals' : '/goals/${Uri.encodeComponent(goal.key)}';
  }

  void _open(TourStep? step) => ref.read(routerProvider).go(switch (step) {
    TourStep.budgets => '/budgets',
    TourStep.targets => _firstTarget(),
    TourStep.bills => '/bills',
    _ => '/home',
  });
}

final tourProvider = NotifierProvider<TourController, TourState?>(
  TourController.new,
);
