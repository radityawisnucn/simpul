import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../data/google_auth.dart';
import 'session_controller.dart';

/// Deletes the account with the password or a fresh Google ID token,
/// then signs out locally; the router then lands on welcome.
class DeleteAccountController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({String? password, String? googleIdToken}) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref
          .read(authRepositoryProvider)
          .deleteAccount(password: password, googleIdToken: googleIdToken);
      await ref.read(sessionControllerProvider.notifier).accountDeleted();
    });
    if (ref.mounted) state = result;
  }
}

final deleteAccountControllerProvider =
    NotifierProvider.autoDispose<DeleteAccountController, AsyncValue<void>>(
      DeleteAccountController.new,
    );

/// Google ID tokens while a confirm dialog listens; sign-in does not.
final googleIdTokensProvider = StreamProvider.autoDispose<String>(
  (ref) => ref.watch(googleAuthProvider).idTokens,
);
