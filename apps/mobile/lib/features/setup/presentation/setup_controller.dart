import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/session_controller.dart';
import '../domain/setup_draft.dart';

/// Holds the draft for the signed-in user; another user starts empty.
class SetupController extends Notifier<SetupDraft> {
  var _ids = 0;

  @override
  SetupDraft build() {
    ref.watch(sessionControllerProvider.select((s) => s.value?.id));
    return const SetupDraft();
  }

  /// Every change goes through a rule on [SetupDraft].
  void apply(SetupDraft Function(SetupDraft draft) change) =>
      state = change(state);

  String newId() => 'd${_ids++}';
}

final setupControllerProvider = NotifierProvider<SetupController, SetupDraft>(
  SetupController.new,
);
