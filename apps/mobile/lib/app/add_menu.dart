import 'package:flutter/material.dart';

import '../core/design/drop_menu.dart';
import '../core/design/motion.dart';
import '../core/design/nav_bar.dart';
import '../core/semantics_ids.dart';
import '../l10n/gen/app_localizations.dart';

enum AddChoice { here, manual, quick, voice, bill, asset }

/// The card that grows out of the Add button (ADR-0070): ways to record, then
/// under a line what is added now and then. [voice] is left
/// out where no speech recogniser exists.
/// [here] is what the page is about; it comes first (ADR-0080).
Future<AddChoice?> showAddMenu(
  BuildContext context, {
  required bool voice,
  AddHere? here,
}) => Navigator.of(
  context,
  rootNavigator: true,
).push(_AddMenuRoute(voice, here, AppLocalizations.of(context).addMenuClose));

typedef AddHere = ({IconData icon, String label});

class _AddMenuRoute extends PopupRoute<AddChoice> {
  _AddMenuRoute(this.voice, this.here, this.barrierLabel);

  final bool voice;
  final AddHere? here;

  @override
  final String barrierLabel;

  @override
  Color get barrierColor => Colors.black12;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => motionTime;

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 200);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final media = MediaQuery.of(context);
    final bar = SimpulNavBar.heightFor(
      media.size.width - 2 * SimpulNavBar.margin,
    );
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            SimpulNavBar.lift(media.padding.bottom) + bar + 8,
          ),
          child: _Menu(voice: voice, here: here),
        ),
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final t = animation.drive(CurveTween(curve: motionCurve));
    return FadeTransition(
      opacity: t,
      child: ScaleTransition(
        // From where the button is, under the card.
        alignment: Alignment.bottomCenter,
        scale: t.drive(Tween(begin: 0.8, end: 1)),
        child: child,
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.voice, this.here});

  final bool voice;
  final AddHere? here;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    Widget item(AddChoice choice, String id, IconData icon, String label) =>
        Semantics(
          identifier: id,
          button: true,
          child: PressScale(
            child: InkWell(
              onTap: () => Navigator.pop(context, choice),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: Row(
                    spacing: 16,
                    children: [
                      Icon(icon, size: 22, color: colors.onSurface),
                      Expanded(
                        child: Text(
                          label,
                          style: theme.textTheme.bodyLarge!.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

    return Material(
      color: menuColor(context),
      elevation: 12,
      shadowColor: Colors.black54,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 232, maxWidth: 320),
        child: IntrinsicWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (here case final here?) ...[
                  item(
                    AddChoice.here,
                    SemanticsIds.addMenuHereItem,
                    here.icon,
                    here.label,
                  ),
                  const Divider(height: 17, indent: 20, endIndent: 20),
                ],
                item(
                  AddChoice.manual,
                  SemanticsIds.addMenuManualItem,
                  Icons.swap_vert,
                  l10n.addMenuManual,
                ),
                item(
                  AddChoice.quick,
                  SemanticsIds.addMenuQuickItem,
                  Icons.bolt,
                  l10n.addMenuQuick,
                ),
                if (voice)
                  item(
                    AddChoice.voice,
                    SemanticsIds.addMenuVoiceItem,
                    Icons.mic_none,
                    l10n.addMenuVoice,
                  ),
                const Divider(height: 17, indent: 20, endIndent: 20),
                item(
                  AddChoice.bill,
                  SemanticsIds.addMenuBillItem,
                  Icons.event_repeat,
                  l10n.billsAdd,
                ),
                item(
                  AddChoice.asset,
                  SemanticsIds.addMenuAssetItem,
                  Icons.business_center_outlined,
                  l10n.wealthAddAsset,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
