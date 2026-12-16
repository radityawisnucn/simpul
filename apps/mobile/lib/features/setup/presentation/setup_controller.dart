import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/idempotency_key.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/setup_draft.dart';

typedef SetupAttempt = ({String key, DateTime now, String locale});

/// Holds the draft for the signed-in user; another user starts empty.
class SetupController extends Notifier<SetupDraft> {
  var _ids = 0;
  SetupAttempt? _attempt;

  @override
  SetupDraft build() {
    ref.watch(sessionControllerProvider.select((s) => s.value?.id));
    _attempt = null;
    return const SetupDraft();
  }

  /// Every change goes through a rule on [SetupDraft].
  void apply(SetupDraft Function(SetupDraft draft) change) {
    _attempt = null;
    state = change(state);
  }

  /// What saving this draft sends besides the draft: the `Idempotency-Key`,
  /// the clock (income date) and the language, fixed by the first call until
  /// the draft changes. A retry after a timeout, past midnight or after a
  /// language switch sends the same body under the same key and replays.
  SetupAttempt attempt(String locale) => _attempt ??= (
    key: newIdempotencyKey(),
    now: DateTime.now(),
    locale: locale,
  );

  String newId() => 'd${_ids++}';
}

final setupControllerProvider = NotifierProvider<SetupController, SetupDraft>(
  SetupController.new,
);
