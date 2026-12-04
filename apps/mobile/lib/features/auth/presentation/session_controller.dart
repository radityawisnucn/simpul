import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

import '../data/auth_repository.dart';

/// The signed-in user, or null when signed out.
class SessionController extends AsyncNotifier<Me?> {
  Future<bool>? _refreshing;

  @override
  Future<Me?> build() async =>
      (await ref.read(authRepositoryProvider).restore())?.user;

  Future<void> signedIn(AuthSession session) async {
    // Let a pending restore finish first so it cannot overwrite this session.
    await future.then((_) {}, onError: (_) {});
    state = AsyncData(session.user);
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }

  /// Single-flight: parallel 401s share one refresh call.
  Future<bool> refreshAccess() =>
      _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<bool> _refresh() async {
    try {
      final session = await ref.read(authRepositoryProvider).restore();
      state = AsyncData(session?.user);
      return session != null;
    } catch (_) {
      state = const AsyncData(null);
      return false;
    }
  }
}

final sessionControllerProvider = AsyncNotifierProvider<SessionController, Me?>(
  SessionController.new,
);
