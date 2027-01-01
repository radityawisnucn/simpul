import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

import '../../cards/data/cards_cache.dart';
import '../data/auth_repository.dart';

/// A store that hangs (a blocked IndexedDB open) must not hold a sign-out.
const _wipeTimeout = Duration(seconds: 3);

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

  /// Whether signing in now takes what this session holds along: it is one
  /// without an account. Renews its token first, which is what proves it.
  Future<bool> bringsDemo() async {
    if (!(state.value?.isDemo ?? false)) return false;
    await refreshAccess();
    return state.value?.isDemo ?? false;
  }

  void passwordSet() {
    final me = state.value;
    if (me != null) state = AsyncData(me.rebuild((b) => b..hasPassword = true));
  }

  /// The language was changed in Settings; keeps `me` in step with the account.
  void localeChanged(String code) {
    final me = state.value;
    if (me != null) {
      state = AsyncData(
        me.rebuild((b) => b..locale = MeLocaleEnum.valueOf(code)),
      );
    }
  }

  /// Setup is finished (saved to the server, or the demo sample was chosen).
  void setupFinished() {
    final me = state.value;
    if (me != null) state = AsyncData(me.rebuild((b) => b..isOnboarded = true));
  }

  /// The repository already cleared the tokens; the server has no session.
  Future<void> accountDeleted() async {
    await _wipeCards();
    state = const AsyncData(null);
  }

  /// Card numbers on the device go with the session.
  Future<void> _wipeCards() async {
    // The copy is a courtesy: a store that fails must not stop a sign-out.
    try {
      await ref.read(cardsCacheProvider).clear().timeout(_wipeTimeout);
    } on Object {
      // Nothing more to do: the next user never reads this copy (userId); a
      // wipe that timed out goes on in the background.
    }
  }

  Future<void> logout() async {
    try {
      await ref.read(authRepositoryProvider).logout();
    } finally {
      await _wipeCards();
      state = const AsyncData(null);
    }
  }

  /// Every provider keyed on the user id starts over in the new Space. The
  /// switch spends the refresh token, so it must not run beside a refresh.
  Future<void> switchSpace(String id) async {
    while (_refreshing != null) {
      await _refreshing;
    }
    final session = Completer<bool>();
    _refreshing = session.future;
    try {
      final next = await ref.read(authRepositoryProvider).switchSpace(id);
      // First, so no screen of the old Space sends with the new token.
      state = AsyncData(next.user);
      await _wipeCards();
    } finally {
      _refreshing = null;
      session.complete(false);
    }
  }

  /// Single-flight: parallel 401s share one refresh call.
  Future<bool> refreshAccess() =>
      _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  /// Only a rejected refresh token signs out: restore turns a 401 into null.
  /// Network errors and 5xx keep the session; the caller's error passes on.
  Future<bool> _refresh() async {
    try {
      final session = await ref.read(authRepositoryProvider).restore();
      state = AsyncData(session?.user);
      return session != null;
    } catch (_) {
      return false;
    }
  }
}

final sessionControllerProvider = AsyncNotifierProvider<SessionController, Me?>(
  SessionController.new,
);

/// The id of the signed-in user, which is also the Space's; null signed out.
/// The key of every provider whose previous value must not outlive the user.
final sessionUserProvider = Provider<String?>(
  (ref) => ref.watch(sessionControllerProvider.select((s) => s.value?.id)),
);
