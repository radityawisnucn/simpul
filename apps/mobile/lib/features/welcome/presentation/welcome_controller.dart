import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/idempotency_key.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/session_controller.dart';

/// Starts a session without an account; the router then leaves the page.
class WelcomeController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  /// Empty, for what was just filled in.
  Future<void> startDemo() => _start((repo) => repo.startDemo());

  /// With the sample in it. That is a Space of its own (ADR-0061), so it stays
  /// apart from what the user puts in later (ADR-0072).
  Future<void> trySample() => _start((repo) async {
    await repo.startDemo();
    final sample = await repo.createSampleSpace(
      idempotencyKey: newIdempotencyKey(),
    );
    return repo.switchSpace(sample.id);
  });

  Future<void> _start(
    Future<AuthSession> Function(AuthRepository repo) open,
  ) async {
    // Two taps in one frame would otherwise create two demo users.
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final session = await open(ref.read(authRepositoryProvider));
      await ref.read(sessionControllerProvider.notifier).signedIn(session);
    });
  }
}

final welcomeControllerProvider =
    AsyncNotifierProvider<WelcomeController, void>(WelcomeController.new);

/// The knot of the splash is on the screen, for Welcome to take over.
class SplashKnot {
  var waiting = false;

  /// Once: whoever comes back to Welcome does not see it fly again.
  bool take() {
    final was = waiting;
    waiting = false;
    return was;
  }
}

final splashKnotProvider = Provider<SplashKnot>((ref) => SplashKnot());
