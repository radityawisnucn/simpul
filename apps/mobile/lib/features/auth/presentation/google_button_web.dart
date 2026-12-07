import 'package:flutter/widgets.dart';
import 'package:google_sign_in_web/web_only.dart' as web;

import '../data/google_auth.dart';

/// Web must use Google's rendered button; its result arrives as an ID token.
Widget platformGoogleButton(GoogleAuth auth, {required bool busy}) =>
    web.renderButton();
