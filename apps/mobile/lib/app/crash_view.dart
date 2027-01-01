import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/semantics_ids.dart';
import '../l10n/gen/app_localizations.dart';
import 'router.dart';

/// Stands where a widget failed to build, instead of the blank grey of a
/// release build. The way out is a new router: new pages, same session.
class CrashView extends StatelessWidget {
  const CrashView({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final l10n =
          Localizations.of<AppLocalizations>(context, AppLocalizations) ??
          lookupAppLocalizations(const Locale('id'));
      // Only a part of a screen failed: the rest still works around it.
      if (box.maxWidth < 200 || box.maxHeight < 160) {
        return const SizedBox.shrink();
      }
      final colors = Theme.of(context).colorScheme;
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Material(
          color: colors.surface,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  Semantics(
                    identifier: SemanticsIds.crashText,
                    liveRegion: true,
                    child: Text(l10n.crashText, textAlign: TextAlign.center),
                  ),
                  Semantics(
                    identifier: SemanticsIds.crashReloadButton,
                    child: FilledButton(
                      onPressed: () => ProviderScope.containerOf(
                        context,
                        listen: false,
                      ).invalidate(routerProvider),
                      child: Text(l10n.crashReload),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
