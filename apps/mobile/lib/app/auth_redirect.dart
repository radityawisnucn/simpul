import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

const _signedOutRoutes = {
  '/welcome',
  '/intro',
  '/login',
  '/register',
  '/forgot-password',
};

/// Where the router sends [location] for this [session]; null keeps it.
/// A failed restore counts as signed out; the stored refresh token stays.
String? authRedirect({
  required AsyncValue<Me?> session,
  required String location,
  bool introSeen = true,
}) {
  if (session.isLoading && !session.hasValue && !session.hasError) {
    return location == '/' ? null : '/';
  }
  final signedIn = !session.hasError && session.value != null;
  if (!signedIn) {
    // Only a cold start shows the intro; a deep link goes to welcome.
    if (location == '/' && !introSeen) return '/intro';
    return _signedOutRoutes.contains(location) ? null : '/welcome';
  }
  // Spec F-01: nothing else is reachable before setup is done.
  final me = session.value!;
  final inSetup = location.startsWith('/setup');
  if (!me.isOnboarded) {
    // A demo user first picks sample data or an empty start.
    if (!inSetup) return me.isDemo ? '/setup/start' : '/setup/income';
    return location == '/setup/start' && !me.isDemo ? '/setup/income' : null;
  }
  return inSetup || location == '/' || _signedOutRoutes.contains(location)
      ? '/home'
      : null;
}
