import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/idempotency_key.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/setup_draft.dart';

typedef SetupAttempt = ({String key, DateTime now, String locale});

/// Holds the draft, also before there is a user. Signing in keeps it, and so
/// does a session that expires; another user or an account that is already set
/// up starts empty (ADR-0034).
class SetupController extends Notifier<SetupDraft> {
  static const _empty = SetupDraft();

  var _ids = 0;
  SetupAttempt? _attempt;
  String? _owner;

  /// The user chose how to keep the draft and is signing in to send it.
  var keeping = false;

  @override
  SetupDraft build() {
    _owner = ref.read(sessionControllerProvider).value?.id;
    ref.listen(sessionControllerProvider.select((s) => s.value), (_, me) {
      if (me == null) {
        // A session that expires in the middle leaves its draft to its own
        // user. With nothing filled in, whoever comes next starts one.
        if (identical(state, _empty)) _owner = null;
        return;
      }
      if (me.isOnboarded || _owner != null && _owner != me.id) drop();
      _owner = me.id;
    });
    return _empty;
  }

  void drop() {
    _owner = null;
    apply((_) => _empty);
  }

  /// Whether the review should send at once; asking uses the answer up.
  bool takeKeeping() {
    final take = keeping;
    keeping = false;
    return take;
  }

  /// Every change goes through a rule on [SetupDraft].
  void apply(SetupDraft Function(SetupDraft draft) change) {
    _attempt = null;
    keeping = false;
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
