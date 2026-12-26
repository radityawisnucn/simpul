import 'package:flutter/material.dart';

import '../core/design/nav_bar.dart';
import '../core/design/tokens.dart';
import '../core/semantics_ids.dart';
import '../l10n/gen/app_localizations.dart';

enum AddChoice { quick, manual, asset, bill, voice }

/// The small menu that grows out of the Add button (ADR-0028). [voice] is
/// left out where no speech recogniser exists.
Future<AddChoice?> showAddMenu(BuildContext context, {required bool voice}) =>
    showGeneralDialog<AddChoice>(
      context: context,
      barrierDismissible: true,
      barrierLabel: AppLocalizations.of(context).addMenuClose,
      barrierColor: Colors.black26,
      transitionDuration: const Duration(milliseconds: 220),
      transitionBuilder: (context, animation, _, child) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          alignment: Alignment.bottomCenter,
          scale: Tween(begin: 0.7, end: 1.0).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
              reverseCurve: Curves.easeIn,
            ),
          ),
          child: child,
        ),
      ),
      pageBuilder: (context, _, _) => SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            // The bar, its margins and a gap.
            padding: EdgeInsets.only(bottom: SimpulNavBar.size.height + 24),
            child: _Menu(voice: voice),
          ),
        ),
      ),
    );

class _Menu extends StatelessWidget {
  const _Menu({required this.voice});

  final bool voice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Material(
      color: dark ? WarnaDark.navBar : Warna.navBar,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 200, maxWidth: 280),
        child: IntrinsicWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (choice, id, icon, label) in [
                  (
                    AddChoice.quick,
                    SemanticsIds.addMenuQuickItem,
                    Icons.short_text,
                    l10n.addMenuQuick,
                  ),
                  (
                    AddChoice.manual,
                    SemanticsIds.addMenuManualItem,
                    Icons.dialpad,
                    l10n.addMenuManual,
                  ),
                  (
                    AddChoice.asset,
                    SemanticsIds.addMenuAssetItem,
                    Icons.show_chart,
                    l10n.addMenuAsset,
                  ),
                  (
                    AddChoice.bill,
                    SemanticsIds.addMenuBillItem,
                    Icons.event_repeat,
                    l10n.billsAdd,
                  ),
                  if (voice)
                    (
                      AddChoice.voice,
                      SemanticsIds.addMenuVoiceItem,
                      Icons.mic_none,
                      l10n.addMenuVoice,
                    ),
                ])
                  Semantics(
                    identifier: id,
                    button: true,
                    child: InkWell(
                      onTap: () => Navigator.pop(context, choice),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        child: Row(
                          spacing: 14,
                          children: [
                            Icon(icon, size: 22, color: Palet.putih),
                            Expanded(
                              child: Text(
                                label,
                                style: theme.textTheme.titleMedium!.copyWith(
                                  color: Palet.putih,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
