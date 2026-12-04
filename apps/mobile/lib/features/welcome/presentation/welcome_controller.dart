import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/session_controller.dart';

/// Demo name once started; null before the first tap.
class WelcomeController extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async => null;

  Future<void> startDemo() async {
    // Two taps in one frame would otherwise create two demo users.
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final session = await ref.read(authRepositoryProvider).startDemo();
      await ref.read(sessionControllerProvider.notifier).signedIn(session);
      return session.user.displayName;
    });
  }
}

final welcomeControllerProvider =
    AsyncNotifierProvider<WelcomeController, String?>(WelcomeController.new);
