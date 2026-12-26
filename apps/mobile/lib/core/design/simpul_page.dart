import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import 'keep_height.dart';
import 'sheet.dart';
import 'simpul_theme.dart';

/// Page shell from the mockups: round back button, large title, scrolling
/// content, and actions that sit at the bottom but scroll when space runs out.
class SimpulPage extends StatelessWidget {
  const SimpulPage({
    super.key,
    this.title,
    required this.children,
    this.subtitle,
    this.backId,
    this.onBack,
    this.trailing,
    this.actions = const [],
    this.compact = false,
    this.backIcon = Icons.chevron_left,
    this.centered = false,
    this.titleHint,
  });

  final String? title;
  final String? subtitle;

  /// Semantics identifier of the back button; no [onBack] hides the header.
  final String? backId;
  final VoidCallback? onBack;

  /// Sits at the end of the header, e.g. the setup progress ring.
  final Widget? trailing;
  final List<Widget> children;
  final List<Widget> actions;

  /// A small title beside the back button instead of the large one.
  final bool compact;

  /// The glyph of the back button; a form that closes shows a cross.
  final IconData backIcon;

  /// Title and subtitle in the middle and a bare back arrow: the setup steps.
  final bool centered;

  /// Read out after the title, not drawn.
  final String? titleHint;

  /// Phone width on wide screens (spec 12.1).
  static const maxWidth = 430.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (onBack != null || trailing != null || compact || centered)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
                child: Row(
                  children: [
                    // Every step starts at the same height.
                    if (centered) const SizedBox(height: 44),
                    if (onBack != null)
                      Semantics(
                        identifier: backId,
                        child: IconButton.filled(
                          icon: Icon(backIcon),
                          tooltip: backIcon == Icons.close
                              ? AppLocalizations.of(context).close
                              : AppLocalizations.of(context).back,
                          style: IconButton.styleFrom(
                            fixedSize: const Size.square(44),
                            backgroundColor: centered
                                ? Colors.transparent
                                : theme.colorScheme.surface,
                            foregroundColor: theme.colorScheme.onSurface,
                          ),
                          onPressed: onBack,
                        ),
                      ),
                    Expanded(
                      child: compact && title != null
                          ? Semantics(
                              header: true,
                              child: Text(
                                title!,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    ?trailing,
                    // Keeps the small title centred.
                    if (compact && trailing == null && onBack != null)
                      const SizedBox(width: 44),
                  ],
                ),
              ),
            Padding(
              padding: compact
                  ? const EdgeInsets.fromLTRB(16, 10, 16, 8)
                  : const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (title != null && !compact)
                    Semantics(
                      header: true,
                      hint: titleHint,
                      child: Text(
                        title!,
                        textAlign: centered ? TextAlign.center : null,
                        style: centered
                            ? theme.textTheme.headlineSmall
                            : theme.textTheme.headlineMedium,
                      ),
                    ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      subtitle!,
                      textAlign: centered ? TextAlign.center : null,
                      style: centered
                          ? introBody(theme)
                          : theme.textTheme.bodyLarge!.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                    ),
                  ],
                  if (title != null && !compact) const SizedBox(height: 28),
                  ...children,
                ],
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: actions,
          ),
        ),
      ],
    );
    if (InSheet.of(context)) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(child: KeepHeight(child: content)),
      );
    }
    return Scaffold(
      body: SafeArea(
        // Content scrolls behind the tab bar and ends above it.
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxWidth),
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.paddingOf(context).bottom,
                    ),
                    child: content,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
