import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import 'session_controller.dart';

/// Sets a first password for a Google-only user; data is true once saved.
class SetPasswordController extends Notifier<AsyncValue<bool>> {
  @override
  AsyncValue<bool> build() => const AsyncData(false);

  Future<void> submit(String newPassword) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(authRepositoryProvider)
          .setPassword(newPassword: newPassword);
      ref.read(sessionControllerProvider.notifier).passwordSet();
      return true;
    });
    if (ref.mounted) state = result;
  }
}

final setPasswordControllerProvider =
    NotifierProvider.autoDispose<SetPasswordController, AsyncValue<bool>>(
      SetPasswordController.new,
    );
