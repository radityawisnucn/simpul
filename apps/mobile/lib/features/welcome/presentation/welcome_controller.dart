import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/demo_repository.dart';

/// Demo name once started; null before the first tap.
class WelcomeController extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async => null;

  Future<void> startDemo() async {
    // Two taps in one frame would otherwise create two demo users.
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(demoRepositoryProvider).startDemo(),
    );
  }
}

final welcomeControllerProvider =
    AsyncNotifierProvider<WelcomeController, String?>(WelcomeController.new);
