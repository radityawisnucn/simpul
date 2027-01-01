import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import 'session_controller.dart';

class LoginController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({required String email, required String password}) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final session = ref.read(sessionControllerProvider.notifier);
    final result = await AsyncValue.guard(() async {
      final signedIn = await ref
          .read(authRepositoryProvider)
          .login(
            email: email,
            password: password,
            keepDemo: await session.bringsDemo(),
          );
      await session.signedIn(signedIn);
    });
    // Signing in navigates away, which may dispose this controller.
    if (ref.mounted) state = result;
  }
}

final loginControllerProvider =
    NotifierProvider.autoDispose<LoginController, AsyncValue<void>>(
      LoginController.new,
    );
