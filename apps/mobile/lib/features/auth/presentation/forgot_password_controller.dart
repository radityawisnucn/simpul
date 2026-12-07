import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';

enum ForgotStep { email, code, done }

/// Request a reset code, then set a new password with it.
/// Data is the step reached; an error keeps the screen on its step.
class ForgotPasswordController extends Notifier<AsyncValue<ForgotStep>> {
  @override
  AsyncValue<ForgotStep> build() => const AsyncData(ForgotStep.email);

  Future<void> requestReset(String email) => _run(() async {
    await ref.read(authRepositoryProvider).requestReset(email);
    return ForgotStep.code;
  });

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => _run(() async {
    await ref
        .read(authRepositoryProvider)
        .resetPassword(email: email, code: code, newPassword: newPassword);
    return ForgotStep.done;
  });

  Future<void> _run(Future<ForgotStep> Function() call) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(call);
    if (ref.mounted) state = result;
  }
}

final forgotPasswordControllerProvider =
    NotifierProvider.autoDispose<
      ForgotPasswordController,
      AsyncValue<ForgotStep>
    >(ForgotPasswordController.new);
