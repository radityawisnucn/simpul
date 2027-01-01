import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

const _accountRoutes = {'/login', '/register', '/forgot-password'};
const _signedOutRoutes = {'/welcome', ..._accountRoutes};

/// Where the router sends [location] for this [session]; null keeps it.
/// [keeping]: this sign-in is meant to save the setup draft (ADR-0034).
/// A failed restore counts as signed out; the stored refresh token stays.
String? authRedirect({
  required AsyncValue<Me?> session,
  required String location,
  bool keeping = false,
}) {
  if (session.isLoading && !session.hasValue && !session.hasError) {
    return location == '/' ? null : '/';
  }
  final signedIn = !session.hasError && session.value != null;
  if (!signedIn) {
    // Setup comes before the account; only its end needs a session.
    final filling = location.startsWith('/setup/') && location != '/setup/done';
    return filling || _signedOutRoutes.contains(location) ? null : '/welcome';
  }
  // Spec F-01: nothing else is reachable before setup is done.
  final me = session.value!;
  final inSetup = location.startsWith('/setup');
  // Without an account there is always a way to one.
  if (me.isDemo && _accountRoutes.contains(location)) return null;
  if (!me.isOnboarded) {
    if (location == '/setup/keep' || keeping && !inSetup) {
      return '/setup/review';
    }
    return inSetup ? null : '/setup/choose';
  }
  return inSetup || location == '/' || _signedOutRoutes.contains(location)
      ? '/home'
      : null;
}
