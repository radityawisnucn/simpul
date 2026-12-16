import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../data/google_auth.dart';

/// Android starts sign-in from our own button.
Widget platformGoogleButton(GoogleAuth auth, {required bool busy}) => Builder(
  builder: (context) => FilledButton.tonal(
    style: FilledButton.styleFrom(shape: const StadiumBorder()),
    onPressed: busy || !auth.canAuthenticate ? null : auth.authenticate,
    child: Text(AppLocalizations.of(context).googleSignIn),
  ),
);
