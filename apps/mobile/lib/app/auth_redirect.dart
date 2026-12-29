import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

const _signedOutRoutes = {
  '/welcome',
  '/login',
  '/register',
  '/forgot-password',
};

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
    // Setup comes before the account; only its two ends need a session.
    final filling =
        location.startsWith('/setup/') &&
        location != '/setup/start' &&
        location != '/setup/done';
    return filling || _signedOutRoutes.contains(location) ? null : '/welcome';
  }
  // Spec F-01: nothing else is reachable before setup is done.
  final me = session.value!;
  final inSetup = location.startsWith('/setup');
  if (!me.isOnboarded) {
    if (location == '/setup/keep' || keeping && !inSetup) {
      return '/setup/review';
    }
    // A demo user first picks sample data or an empty start; a Space they add
    // later is one they want to fill in themselves.
    final asks = me.isDemo && me.spaceName == null;
    if (!inSetup) return asks ? '/setup/start' : '/setup/choose';
    return location == '/setup/start' && !asks ? '/setup/choose' : null;
  }
  return inSetup || location == '/' || _signedOutRoutes.contains(location)
      ? '/home'
      : null;
}
