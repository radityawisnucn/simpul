import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../data/google_auth.dart';
import 'google_button_io.dart'
    if (dart.library.js_interop) 'google_button_web.dart';
import 'google_sign_in_controller.dart';

/// Google sign-in for the login and register screens; hidden without a client id.
class GoogleButton extends ConsumerWidget {
  const GoogleButton({super.key, required this.semanticsId, this.controller});

  final String semanticsId;

  /// Handles the ID tokens and is busy meanwhile; defaults to sign-in.
  final ProviderListenable<AsyncValue<void>>? controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(googleWebClientIdProvider).isEmpty) {
      return const SizedBox.shrink();
    }
    // Watching keeps the controller listening for ID tokens.
    final busy = ref
        .watch(controller ?? googleSignInControllerProvider)
        .isLoading;
    if (!ref.watch(googleReadyProvider).hasValue) {
      return const SizedBox.shrink();
    }
    return Semantics(
      identifier: semanticsId,
      child: platformGoogleButton(ref.watch(googleAuthProvider), busy: busy),
    );
  }
}
