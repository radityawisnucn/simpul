import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/idempotency_key.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/setup_draft.dart';

/// Holds the draft for the signed-in user; another user starts empty.
class SetupController extends Notifier<SetupDraft> {
  var _ids = 0;
  String? _attemptKey;

  @override
  SetupDraft build() {
    ref.watch(sessionControllerProvider.select((s) => s.value?.id));
    _attemptKey = null;
    return const SetupDraft();
  }

  /// Every change goes through a rule on [SetupDraft].
  void apply(SetupDraft Function(SetupDraft draft) change) {
    _attemptKey = null;
    state = change(state);
  }

  /// The `Idempotency-Key` of saving this draft: the same until the draft
  /// changes, so a retry after a timeout replays instead of saving twice.
  String get attemptKey => _attemptKey ??= newIdempotencyKey();

  String newId() => 'd${_ids++}';
}

final setupControllerProvider = NotifierProvider<SetupController, SetupDraft>(
  SetupController.new,
);
