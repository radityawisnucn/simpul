import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import 'keep_height.dart';
import 'sheet.dart';
import 'simpul_theme.dart';

/// Page shell: the title beside a round back button (ADR-0054), scrolling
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

  /// The glyph of the back button. A form that closes shows a cross and its
  /// title small in the middle, like any other sheet.
  final IconData backIcon;

  /// Title and subtitle in the middle and a bare back arrow: the setup steps.
  final bool centered;

  /// Read out after the title, not drawn.
  final String? titleHint;

  /// Phone width on wide screens (spec 12.1): the widest phone there is.
  static const maxWidth = 440.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final sheet = InSheet.of(context);
    // Every sheet has the same head: close or back, and the title in the middle.
    final sheetTitle = sheet != null;
    final middle = centered || sheetTitle;
    final icon = !sheetTitle
        ? backIcon
        : sheet.step
        ? Icons.chevron_left
        : Icons.close;
    final header = title == null && onBack == null && trailing == null
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
            child: ConstrainedBox(
              // Every step starts at the same height.
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                spacing: 10,
                children: [
                  if (onBack != null)
                    Semantics(
                      identifier: backId,
                      child: IconButton.filled(
                        icon: Icon(icon),
                        tooltip: icon == Icons.close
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
                    )
                  else if (middle)
                    const SizedBox(width: 48),
                  Expanded(
                    child: title == null
                        ? const SizedBox.shrink()
                        : Semantics(
                            header: true,
                            hint: titleHint,
                            child: Text(
                              title!,
                              // A question of setup is never cut short.
                              maxLines: centered ? null : 2,
                              overflow: centered ? null : TextOverflow.ellipsis,
                              textAlign: middle ? TextAlign.center : null,
                              style: sheetTitle
                                  ? text.titleMedium
                                  : text.headlineSmall,
                            ),
                          ),
                  ),
                  // As wide as the back button with its margin: the title stays in the middle.
                  if (trailing != null)
                    trailing!
                  else if (middle)
                    const SizedBox(width: 48),
                ],
              ),
            ),
          );
    final fields = Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (subtitle != null)
            Padding(
              padding: EdgeInsets.fromLTRB(4, 0, 4, centered ? 28 : 20),
              child: Text(
                subtitle!,
                textAlign: centered ? TextAlign.center : null,
                style: centered
                    ? introBody(theme)
                    : text.bodyLarge!.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
              ),
            )
          else if (centered)
            const SizedBox(height: 18),
          ...children,
        ],
      ),
    );
    final foot = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: actions,
      ),
    );
    if (sheet != null && sheet.full) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?header,
            Expanded(child: SingleChildScrollView(child: fields)),
            foot,
          ],
        ),
      );
    }
    final content = Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [if (sheet == null) ?header, fields],
        ),
        foot,
      ],
    );
    if (sheet != null) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        // The head stays: closing and saving are always within reach.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ?header,
            Flexible(child: KeepHeightScroll(child: content)),
          ],
        ),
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
