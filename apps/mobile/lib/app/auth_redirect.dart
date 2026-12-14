import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

const _signedOutRoutes = {
  '/welcome',
  '/login',
  '/register',
  '/forgot-password',
};

/// Where the router sends [location] for this [session]; null keeps it.
/// A failed restore counts as signed out; the stored refresh token stays.
String? authRedirect({
  required AsyncValue<Me?> session,
  required String location,
}) {
  if (session.isLoading && !session.hasValue && !session.hasError) {
    return location == '/' ? null : '/';
  }
  final signedIn = !session.hasError && session.value != null;
  if (!signedIn) {
    return _signedOutRoutes.contains(location) ? null : '/welcome';
  }
  // Spec F-01: nothing else is reachable before setup is done.
  final inSetup = location.startsWith('/setup');
  if (!session.value!.isOnboarded) return inSetup ? null : '/setup/income';
  return inSetup || location == '/' || _signedOutRoutes.contains(location)
      ? '/home'
      : null;
}
