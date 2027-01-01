import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../data/google_auth.dart';
import 'session_controller.dart';

/// Turns Google ID tokens into a Simpul session.
class GoogleSignInController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() {
    final tokens = ref
        .watch(googleAuthProvider)
        .idTokens
        .listen(
          _signIn,
          onError: (Object e, StackTrace s) {
            if (ref.mounted) state = AsyncError(e, s);
          },
        );
    ref.onDispose(tokens.cancel);
    return const AsyncData(null);
  }

  Future<void> _signIn(String idToken) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final session = ref.read(sessionControllerProvider.notifier);
    final result = await AsyncValue.guard(() async {
      final signedIn = await ref
          .read(authRepositoryProvider)
          .signInWithGoogle(idToken, keepDemo: await session.bringsDemo());
      await session.signedIn(signedIn);
    });
    // Signing in navigates away, which may dispose this controller.
    if (ref.mounted) state = result;
  }
}

final googleSignInControllerProvider =
    NotifierProvider.autoDispose<GoogleSignInController, AsyncValue<void>>(
      GoogleSignInController.new,
    );

/// Initializes the Google plugin once; the button waits for it.
final googleReadyProvider = FutureProvider<void>(
  (ref) => ref.watch(googleAuthProvider).init(),
);
