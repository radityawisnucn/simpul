import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import 'session_controller.dart';

class RegisterController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({
    required String displayName,
    required String email,
    required String password,
  }) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final session = ref.read(sessionControllerProvider.notifier);
    final result = await AsyncValue.guard(() async {
      final signedIn = await ref
          .read(authRepositoryProvider)
          .register(
            email: email,
            password: password,
            displayName: displayName,
            keepDemo: await session.bringsDemo(),
          );
      await session.signedIn(signedIn);
    });
    // Signing in navigates away, which may dispose this controller.
    if (ref.mounted) state = result;
  }
}

final registerControllerProvider =
    NotifierProvider.autoDispose<RegisterController, AsyncValue<void>>(
      RegisterController.new,
    );
