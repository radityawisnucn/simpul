import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

const _signedOutRoutes = {'/welcome', '/login', '/register'};

/// Where the router sends [location] for this [session]; null keeps it.
/// A failed restore counts as signed out; the stored refresh token stays.
String? authRedirect({
  required AsyncValue<Me?> session,
  required String location,
}) {
  // The debug design gallery needs no session; the route only exists when galleryEnabled.
  if (location == '/dev/gallery') return null;
  if (session.isLoading && !session.hasValue && !session.hasError) {
    return location == '/' ? null : '/';
  }
  final signedIn = !session.hasError && session.value != null;
  if (!signedIn) {
    return _signedOutRoutes.contains(location) ? null : '/welcome';
  }
  return location == '/' || _signedOutRoutes.contains(location)
      ? '/home'
      : null;
}
