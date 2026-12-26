import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'keep_height.dart';
import 'simpul_page.dart';

/// Marks what is drawn inside a bottom sheet, so [SimpulPage] leaves out its
/// own Scaffold and is as tall as its content.
class InSheet extends InheritedWidget {
  const InSheet({super.key, this.full = false, required super.child});

  /// As tall as the screen, whatever is in it (ADR-0053).
  final bool full;

  static InSheet? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InSheet>();

  @override
  bool updateShouldNotify(InSheet old) => full != old.full;
}

ModalBottomSheetRoute<T> _route<T>(
  BuildContext context,
  WidgetBuilder builder, {
  RouteSettings? settings,
  bool full = false,
  bool handle = true,
}) => ModalBottomSheetRoute<T>(
  settings: settings,
  builder: (context) => InSheet(
    full: full,
    child: full ? SizedBox.expand(child: builder(context)) : builder(context),
  ),
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: handle,
  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
  constraints: const BoxConstraints(maxWidth: SimpulPage.maxWidth),
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  clipBehavior: Clip.antiAlias,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
  ),
  sheetAnimationStyle: const AnimationStyle(
    curve: Curves.easeOutCubic,
    duration: Duration(milliseconds: 320),
    reverseDuration: Duration(milliseconds: 200),
  ),
);

/// A go_router page that slides up over the screen it was opened from.
class SheetPage<T> extends Page<T> {
  const SheetPage({
    super.key,
    required this.location,
    required this.child,
    this.under = '/home',
    this.full = false,
    this.handle = true,
  });

  final String location;
  final Widget child;

  /// See [InSheet.full].
  final bool full;

  /// False for a sheet that draws its own, to be pulled up by it.
  final bool handle;

  /// What lies under the sheet when it is opened by its address.
  final String under;

  @override
  Route<T> createRoute(BuildContext context) => _route<T>(
    context,
    (_) => _Rooted(location: location, under: under, child: child),
    settings: this,
    full: full,
    handle: handle,
  );
}

/// Opened by its address there is nothing under the sheet and nothing to
/// close it to: [under] goes there first.
class _Rooted extends StatefulWidget {
  const _Rooted({
    required this.location,
    required this.under,
    required this.child,
  });

  final String location;
  final String under;
  final Widget child;

  @override
  State<_Rooted> createState() => _RootedState();
}

class _RootedState extends State<_Rooted> {
  @override
  void initState() {
    super.initState();
    final router = GoRouter.of(context);
    if (router.canPop()) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      router.go(widget.under);
      router.push(widget.location);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// A fixed [header] over content that scrolls and keeps clear of the
/// keyboard.
class SheetBody extends StatelessWidget {
  const SheetBody({
    super.key,
    required this.header,
    required this.children,
    this.bottom,
  });

  final Widget header;
  final List<Widget> children;

  /// Stays at the bottom of the sheet, which then never gets shorter.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      16,
      0,
      16,
      MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        const SizedBox(height: 16),
        Flexible(
          child: bottom == null
              ? SingleChildScrollView(
                  controller: _Pulled.of(context),
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                )
              : KeepHeightScroll(
                  controller: _Pulled.of(context),
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: children,
                      ),
                      bottom!,
                    ],
                  ),
                ),
        ),
      ],
    ),
  );
}

/// The same sheet without a route of its own. [tall] is for a long list: it
/// opens part of the way and can be pulled up to the top.
Future<T?> showSimpulSheet<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool tall = false,
}) => Navigator.of(context, rootNavigator: true).push(
  _route<T>(
    context,
    tall
        ? (context) => DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.68,
            maxChildSize: 1,
            snap: true,
            builder: (context, scroll) =>
                _Pulled(scroll: scroll, child: builder(context)),
          )
        : builder,
  ),
);

/// Hands the list inside a tall sheet the scrolling that pulls the sheet up.
class _Pulled extends InheritedWidget {
  const _Pulled({required this.scroll, required super.child});

  final ScrollController scroll;

  static ScrollController? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Pulled>()?.scroll;

  @override
  bool updateShouldNotify(_Pulled old) => old.scroll != scroll;
}

/// The head of a sheet: close on the left, confirm on the right, and what the
/// sheet is about between them.
class SheetHeader extends StatelessWidget {
  const SheetHeader({
    super.key,
    required this.closeId,
    required this.onClose,
    required this.middle,
    this.confirmId,
    this.confirmLabel,
    this.onConfirm,
    this.busy = false,
    this.confirmIcon = Icons.check,
    this.confirmQuiet = false,
  });

  final String closeId;
  final VoidCallback onClose;
  final Widget middle;

  /// No id: nothing to confirm.
  final String? confirmId;
  final String? confirmLabel;

  /// Null while the sheet cannot be saved.
  final VoidCallback? onConfirm;
  final bool busy;

  /// Another step than saving, such as unlocking, is not drawn as the main one.
  final IconData confirmIcon;
  final bool confirmQuiet;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Semantics(
          identifier: closeId,
          child: IconButton.filled(
            icon: const Icon(Icons.close),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            style: IconButton.styleFrom(
              fixedSize: const Size.square(44),
              backgroundColor: colors.surface,
              foregroundColor: colors.onSurface,
            ),
            onPressed: onClose,
          ),
        ),
        Expanded(child: Center(child: middle)),
        if (confirmId == null)
          const SizedBox(width: 44)
        else
          Semantics(
            identifier: confirmId,
            child: IconButton.filled(
              icon: busy
                  ? SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.onSurface,
                      ),
                    )
                  : Icon(confirmIcon),
              tooltip: confirmLabel,
              style: IconButton.styleFrom(
                fixedSize: const Size.square(44),
                backgroundColor: confirmQuiet
                    ? colors.surface
                    : colors.onSurface,
                foregroundColor: confirmQuiet
                    ? colors.onSurface
                    : colors.surface,
                disabledBackgroundColor: colors.surface,
                disabledForegroundColor: colors.onSurfaceVariant,
              ),
              onPressed: onConfirm,
            ),
          ),
      ],
    );
  }
}
