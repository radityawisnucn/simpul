import 'package:flutter/material.dart';

import 'simpul_page.dart';

/// Above [breakpoint] the whole app is a phone-wide column in the middle of a
/// neutral background, so the tab bar, sheets and dialogs stay as narrow as
/// the pages (spec 12.1). What the app measures is the column, not the window.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  static const breakpoint = 600.0;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width <= breakpoint) return child;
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
