import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import 'session_controller.dart';

enum PasswordSaved { set, changed }

/// Sets a first password (Google-only user) or changes it with the current
/// one; data is what was saved, null until then.
class SetPasswordController extends Notifier<AsyncValue<PasswordSaved?>> {
  @override
  AsyncValue<PasswordSaved?> build() => const AsyncData(null);

  Future<void> submit(String newPassword, {String? current}) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(authRepositoryProvider)
          .setPassword(current: current, newPassword: newPassword);
      ref.read(sessionControllerProvider.notifier).passwordSet();
      return current == null ? PasswordSaved.set : PasswordSaved.changed;
    });
    if (ref.mounted) state = result;
  }
}

final setPasswordControllerProvider =
    NotifierProvider.autoDispose<
      SetPasswordController,
      AsyncValue<PasswordSaved?>
    >(SetPasswordController.new);
