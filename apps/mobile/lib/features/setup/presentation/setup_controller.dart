import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/idempotency_key.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/setup_draft.dart';

/// Holds the draft for the signed-in user; another user starts empty.
class SetupController extends Notifier<SetupDraft> {
  var _ids = 0;
  String? _attemptKey;
  DateTime? _attemptNow;

  @override
  SetupDraft build() {
    ref.watch(sessionControllerProvider.select((s) => s.value?.id));
    _attemptKey = null;
    _attemptNow = null;
    return const SetupDraft();
  }

  /// Every change goes through a rule on [SetupDraft].
  void apply(SetupDraft Function(SetupDraft draft) change) {
    _attemptKey = null;
    _attemptNow = null;
    state = change(state);
  }

  /// The `Idempotency-Key` of saving this draft: the same until the draft
  /// changes, so a retry after a timeout replays instead of saving twice.
  String get attemptKey {
    if (_attemptKey == null) {
      _attemptKey = newIdempotencyKey();
      _attemptNow = DateTime.now();
    }
    return _attemptKey!;
  }

  /// The clock of this attempt: the request body (income date) is built from
  /// it, so a retry after midnight sends the same body under the same key.
  DateTime get attemptNow {
    attemptKey;
    return _attemptNow!;
  }

  String newId() => 'd${_ids++}';
}

final setupControllerProvider = NotifierProvider<SetupController, SetupDraft>(
  SetupController.new,
);
