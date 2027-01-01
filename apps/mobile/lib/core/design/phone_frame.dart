import 'package:flutter/material.dart';

import 'simpul_page.dart';

/// On anything wider than a phone the whole app is a phone-wide column in the
/// middle of a neutral background, so the tab bar, sheets and dialogs stay as narrow as
/// the pages (spec 12.1). What the app measures is the column, not the window.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child, this.bottomInset = 0});

  final Widget child;

  /// Bottom padding for a device that reports none; a keyboard covers it.
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width <= SimpulPage.maxWidth) {
      final bottom = media.padding.bottom == 0 && media.viewInsets.bottom == 0
          ? bottomInset
          : media.padding.bottom;
      return MediaQuery(
        data: media.copyWith(padding: media.padding.copyWith(bottom: bottom)),
        child: child,
      );
    }
    return ColoredBox(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Center(
        child: SizedBox(
          width: SimpulPage.maxWidth,
          child: ClipRect(
            child: MediaQuery(
              data: media.copyWith(
                size: Size(SimpulPage.maxWidth, media.size.height),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
