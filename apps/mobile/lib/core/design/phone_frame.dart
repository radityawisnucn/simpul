import 'package:flutter/material.dart';

import 'simpul_page.dart';

/// Above [breakpoint] the whole app is a phone-wide column in the middle of a
/// neutral background, so the tab bar, sheets and dialogs stay as narrow as
/// the pages (spec 12.1). What the app measures is the column, not the window.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child, this.bottomInset = 0});

  final Widget child;

  /// Bottom padding for a device that reports none; a keyboard covers it.
  final double bottomInset;

  static const breakpoint = 600.0;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width <= breakpoint) {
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
