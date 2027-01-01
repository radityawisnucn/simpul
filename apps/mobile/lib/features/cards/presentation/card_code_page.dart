import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design/motion.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/member_card.dart';
import 'card_deck.dart';

/// The code of [card] over everything else, until it is closed. [bright] says
/// that the screen was turned up for it.
Future<void> showCardCode(
  BuildContext context,
  MemberCard card, {
  required bool bright,
}) => Navigator.of(context, rootNavigator: true).push(
  PageRouteBuilder<void>(
    // Not opaque: the deck below counts as covered otherwise, and dims.
    opaque: false,
    transitionDuration: motionOf(context),
    reverseTransitionDuration: motionOf(context),
    pageBuilder: (_, _, _) => CardCodePage(card: card, bright: bright),
    transitionsBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  ),
);

/// White in both themes: a scanner reads dark bars on a light ground.
class CardCodePage extends StatelessWidget {
  const CardCodePage({super.key, required this.card, required this.bright});

  final MemberCard card;
  final bool bright;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final width = math.min(
      MediaQuery.sizeOf(context).width,
      SimpulPage.maxWidth,
    );
    final ink = TextStyle(color: Palet.tinta);
    void close() => Navigator.of(context).pop();
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): close},
      child: AnnotatedRegion(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: Palet.putih,
          body: SafeArea(
            child: Center(
              child: SizedBox(
                width: width,
                child: Column(
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Semantics(
                          identifier: SemanticsIds.cardCodeCloseButton,
                          container: true,
                          child: IconButton(
                            autofocus: true,
                            icon: const Icon(Icons.close),
                            color: Palet.tinta,
                            tooltip: l10n.cardsClose,
                            onPressed: close,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  card.name,
                                  textAlign: TextAlign.center,
                                  style: text.headlineSmall!.merge(ink),
                                ),
                              ),
                              if (card.note case final note?)
                                Text(
                                  note,
                                  textAlign: TextAlign.center,
                                  style: text.bodyMedium!.merge(ink),
                                ),
                              const SizedBox(height: 24),
                              CardCode(
                                card: card,
                                imageId: SemanticsIds.cardCodeImage,
                                missingId:
                                    SemanticsIds.cardDetailCodeUnavailableText,
                                numberId: SemanticsIds.cardCodeNumberText,
                                copyId: SemanticsIds.cardCodeCopyButton,
                                height: 180,
                                qrSide: width - 48,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Semantics(
                        identifier: SemanticsIds.cardCodeHintText,
                        container: true,
                        child: Text(
                          bright
                              ? l10n.cardsBrightnessRaised
                              : l10n.cardsDetailHint,
                          textAlign: TextAlign.center,
                          style: text.bodySmall!.merge(ink),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
