import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/session_controller.dart';

/// Starts a demo session; the router then leaves welcome.
class WelcomeController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> startDemo() async {
    // Two taps in one frame would otherwise create two demo users.
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final session = await ref.read(authRepositoryProvider).startDemo();
      await ref.read(sessionControllerProvider.notifier).signedIn(session);
    });
  }
}

final welcomeControllerProvider =
    AsyncNotifierProvider<WelcomeController, void>(WelcomeController.new);
