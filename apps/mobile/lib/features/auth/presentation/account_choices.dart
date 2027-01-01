import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api_error.dart';
import '../../../core/design/big_button.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/google_auth.dart';
import 'auth_messages.dart';
import 'google_button.dart';
import 'google_sign_in_controller.dart';

/// The way in with Google, and what went wrong with it.
class GoogleChoice extends ConsumerStatefulWidget {
  const GoogleChoice({super.key, this.onStart, this.enabled = true});

  /// Before Google's page opens.
  final VoidCallback? onStart;
  final bool enabled;

  @override
  ConsumerState<GoogleChoice> createState() => _GoogleChoiceState();
}

class _GoogleChoiceState extends ConsumerState<GoogleChoice> {
  /// Google was asked for in a build that has no client id for it.
  var _noGoogle = false;

  /// Asked for here: a sheet over this page tells of its own.
  var _asked = false;

  void _google() {
    final auth = ref.read(googleAuthProvider);
    if (ref.read(googleClientIdProvider).isEmpty ||
        !ref.read(googleReadyProvider).hasValue ||
        !auth.canAuthenticate) {
      return setState(() => _noGoogle = true);
    }
    widget.onStart?.call();
    setState(() => _asked = true);
    auth.authenticate();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final set = ref.watch(googleClientIdProvider).isNotEmpty;
    // Watching keeps the controller listening for ID tokens.
    final google = set ? ref.watch(googleSignInControllerProvider) : null;
    final ready = set && ref.watch(googleReadyProvider).hasValue;
    // The browser only lets Google's own button start it.
    final web = ready && !ref.watch(googleAuthProvider).canAuthenticate;
    final busy = google?.isLoading ?? false;
    final error = _noGoogle
        ? l10n.googleMissing
        : (_asked || web) && (google?.hasError ?? false)
        ? problemCode(google!.error!) == 'LIMIT_REACHED'
              ? l10n.accountSpacesFull
              : rateLimitMessage(l10n, google.error) ?? l10n.googleFailed
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (web)
          const GoogleButton(semanticsId: SemanticsIds.accountGoogleButton)
        else
          BigButton(
            id: SemanticsIds.accountGoogleButton,
            label: l10n.googleSignIn,
            icon: const _GoogleMark(),
            busy: busy,
            onTap: busy || !widget.enabled ? null : _google,
          ),
        if (error != null)
          Semantics(
            identifier: SemanticsIds.accountErrorText,
            liveRegion: true,
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}

/// Google, an account of its own, or neither: the same three wherever someone
/// without an account is asked (ADR-0072). Whichever is taken, what is there
/// already comes along.
class AccountChoices extends ConsumerWidget {
  const AccountChoices({
    super.key,
    this.onAccount,
    this.onAnonymous,
    this.busy = false,
  });

  /// Before the way to an account opens.
  final VoidCallback? onAccount;

  /// Leaves out the third one when null.
  final VoidCallback? onAnonymous;

  /// The third one is under way.
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final waiting =
        busy ||
        ref.watch(googleClientIdProvider).isNotEmpty &&
            ref.watch(googleSignInControllerProvider).isLoading;

    void open(String path) {
      onAccount?.call();
      context.push(path);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        GoogleChoice(onStart: onAccount, enabled: !waiting),
        BigButton(
          id: SemanticsIds.setupKeepAccountItem,
          label: l10n.keepAccount,
          icon: const Icon(Icons.mail_outline),
          main: true,
          onTap: waiting ? null : () => open('/register'),
        ),
        if (onAnonymous case final go?) ...[
          BigButton(
            id: SemanticsIds.setupKeepAnonymousItem,
            label: l10n.keepAnonymous,
            busy: busy,
            onTap: waiting ? null : go,
          ),
          Text(
            l10n.keepAnonymousHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.welcomeHaveAccount,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Semantics(
              identifier: SemanticsIds.setupKeepLoginItem,
              child: TextButton(
                onPressed: waiting ? null : () => open('/login'),
                child: Text(l10n.login),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Google's G in its four colours.
class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(size: Size.square(20), painter: _GooglePainter());
}

class _GooglePainter extends CustomPainter {
  const _GooglePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final wide = size.width * 0.22;
    final ring = (Offset.zero & size).deflate(wide / 2);
    void arc(double from, double to, Color color) => canvas.drawArc(
      ring,
      from * math.pi / 180,
      (to - from) * math.pi / 180,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = wide,
    );
    // Clockwise from the right.
    arc(0, 48, const Color(0xFF4285F4));
    arc(46, 152, const Color(0xFF34A853));
    arc(150, 210, const Color(0xFFFBBC05));
    arc(208, 318, const Color(0xFFEA4335));
    canvas.drawRect(
      Rect.fromLTWH(
        size.width / 2,
        size.height / 2 - wide / 2,
        size.width / 2,
        wide,
      ),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(_GooglePainter old) => false;
}
