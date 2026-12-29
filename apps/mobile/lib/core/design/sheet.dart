import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';

import 'keep_height.dart';
import 'simpul_page.dart';

/// Marks what is drawn inside a bottom sheet, so [SimpulPage] leaves out its
/// own Scaffold and is as tall as its content.
class InSheet extends InheritedWidget {
  const InSheet({
    super.key,
    this.full = false,
    this.step = false,
    required super.child,
  });

  /// As tall as the screen, whatever is in it (ADR-0053).
  final bool full;

  /// There is a sheet to go back to, so its button is an arrow, not a cross.
  final bool step;

  static InSheet? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InSheet>();

  @override
  bool updateShouldNotify(InSheet old) => full != old.full || step != old.step;
}

_SheetRoute<T> _route<T>(
  BuildContext context,
  WidgetBuilder builder, {
  RouteSettings? settings,
  bool full = false,
  bool handle = true,
  bool answers = false,
  bool stacks = false,
}) => _SheetRoute<T>(
  settings: settings,
  answers: answers,
  stacks: stacks,
  content: (context) =>
      full ? SizedBox.expand(child: builder(context)) : builder(context),
  full: full,
  handle: handle,
  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
);

/// A sheet that slides up over a page, and over another sheet takes its place:
/// the content of one fades into the other while the height changes, so there
/// is one sheet to swipe away (ADR-0062).
class _SheetRoute<T> extends ModalBottomSheetRoute<T> {
  _SheetRoute({
    required WidgetBuilder content,
    required bool full,
    required this.handle,
    required this.answers,
    required this.stacks,
    super.settings,
    super.backgroundColor,
    super.barrierLabel,
  }) : super(
         builder: (context) {
           final route = ModalRoute.of(context)! as _SheetRoute;
           return InSheet(
             full: full,
             step: route._under != null,
             child: _Swapped(
               route: route,
               child: Builder(builder: content),
             ),
           );
         },
         isScrollControlled: true,
         useSafeArea: true,
         showDragHandle: handle,
         constraints: const BoxConstraints(maxWidth: SimpulPage.maxWidth),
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

  final bool handle;

  /// Fills in something for the sheet below: a swipe goes back to that one.
  final bool answers;

  /// Lies on the sheet below, which stays in sight (ADR-0067).
  final bool stacks;

  /// The sheet this one took the place of.
  _SheetRoute<Object?>? _under;
  final _box = GlobalKey();

  /// How far the sheet above has taken over, 0 to 1. Never disposed: the sheet
  /// above can outlive this one by a frame.
  final _taken = ValueNotifier(0.0);

  late final _moves = Listenable.merge([controller, _taken]);

  /// Moves with the finger or away, and no longer in place.
  var _sliding = false;
  var _closing = false;
  double? _from;

  /// The part of the way in which the old content fades out.
  static const _out = 0.35;

  double get _progress =>
      _under == null || _sliding ? 1 : controller!.value.clamp(0, 1).toDouble();

  bool get _visible => _progress > _out && _taken.value <= _out;

  double get _arrived => ((_progress - _out) / (1 - _out)).clamp(0, 1);

  double get _opacity => _arrived * (1 - _taken.value / _out).clamp(0, 1);

  @override
  Animation<double> createAnimation() {
    controller!
      ..addListener(_tell)
      ..addStatusListener((status) {
        if (status.isCompleted) _sliding = true;
      });
    return _InPlace(this, super.createAnimation());
  }

  void _tell() {
    // The sheet below shows again behind one that is swiped back to it.
    if (_under case final under?) {
      under._taken.value = _sliding && answers && controller!.value < 1
          ? 0
          : _progress;
    }
  }

  void _measure() {
    final box = _under?._box.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    const grip = kMinInteractiveDimension;
    _from = box.size.height + (_under!.handle ? grip : 0) - (handle ? grip : 0);
  }

  @override
  void didChangePrevious(Route<dynamic>? previousRoute) {
    super.didChangePrevious(previousRoute);
    if (_known) return;
    _known = true;
    if (stacks || previousRoute is! _SheetRoute) return;
    _under = previousRoute;
    _measure();
    _tell();
  }

  var _known = false;

  @override
  bool didPop(T? result) {
    if (_under case final under?) {
      final swiped = _sliding && controller!.value < 1;
      if (_closing || swiped && !answers) {
        _sliding = true;
        // Not while the navigator is still busy with this one.
        scheduleMicrotask(under._closeToo);
      } else if (!swiped) {
        _sliding = false;
        controller!.reverseDuration = const Duration(milliseconds: 280);
        _measure();
      }
    }
    return super.didPop(result);
  }

  void _close() {
    _closing = true;
    navigator?.pop();
  }

  void _closeToo() {
    if (isCurrent) _close();
  }

  @override
  void dispose() {
    final under = _under;
    if (under != null && !_closing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (under.isActive && under.isCurrent) under._taken.value = 0;
      });
    }
    super.dispose();
  }

  @override
  Color get barrierColor =>
      _under == null ? super.barrierColor : Colors.transparent;

  @override
  Widget buildModalBarrier() => _under == null || answers
      ? super.buildModalBarrier()
      : ModalBarrier(semanticsLabel: barrierLabel, onDismiss: _close);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => ListenableBuilder(
    listenable: _moves,
    builder: (context, child) =>
        Opacity(opacity: _visible ? 1 : 0, child: child),
    child: super.buildPage(context, animation, secondaryAnimation),
  );
}

/// Holds a sheet at its place while it swaps, instead of sliding it.
class _InPlace extends Animation<double> with AnimationWithParentMixin<double> {
  _InPlace(this._route, this.parent);

  final _SheetRoute<Object?> _route;

  @override
  final Animation<double> parent;

  @override
  double get value =>
      _route._under == null || _route._sliding ? parent.value : 1;
}

class _Swapped extends StatelessWidget {
  const _Swapped({required this.route, required this.child});

  final _SheetRoute<Object?> route;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: route._moves,
    builder: (context, child) => Opacity(
      opacity: route._opacity,
      child: _Height(
        key: route._box,
        from: route._from,
        progress: Curves.easeInOutCubic.transform(route._arrived),
        child: child,
      ),
    ),
    child: child,
  );
}

/// As high as [from] at first and as high as its child at the end.
class _Height extends SingleChildRenderObjectWidget {
  const _Height({
    super.key,
    required this.from,
    required this.progress,
    super.child,
  });

  final double? from;
  final double progress;

  @override
  _RenderHeight createRenderObject(BuildContext context) =>
      _RenderHeight(from, progress);

  @override
  void updateRenderObject(BuildContext context, _RenderHeight box) => box
    ..from = from
    ..progress = progress;
}

class _RenderHeight extends RenderProxyBox {
  _RenderHeight(this._from, this._progress);

  double? _from;
  set from(double? value) {
    if (value == _from) return;
    _from = value;
    markNeedsLayout();
  }

  double _progress;
  set progress(double value) {
    if (value == _progress) return;
    _progress = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    final own = child!.size;
    size = constraints
        .copyWith(minHeight: 0)
        .constrain(
          Size(
            own.width,
            lerpDouble(_from ?? own.height, own.height, _progress)!,
          ),
        );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child!.size.height <= size.height) {
      super.paint(context, offset);
      return;
    }
    // The end of the content waits below the edge until the sheet has grown.
    context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
    );
  }
}

/// A go_router page that slides up over the screen it was opened from.
class SheetPage<T> extends Page<T> {
  const SheetPage({
    super.key,
    required this.location,
    required this.child,
    this.under = '/home',
    this.full = false,
    this.handle = true,
    this.answers = false,
  });

  final String location;
  final Widget child;

  /// See [InSheet.full].
  final bool full;

  /// False for a sheet that draws its own, to be pulled up by it.
  final bool handle;

  /// See [showSimpulSheet].
  final bool answers;

  /// What lies under the sheet when it is opened by its address.
  final String under;

  @override
  Route<T> createRoute(BuildContext context) => _route<T>(
    context,
    (_) => _Rooted(location: location, under: under, child: child),
    settings: this,
    full: full,
    handle: handle,
    answers: answers,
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
    this.foot,
  });

  final Widget header;
  final List<Widget> children;

  /// Stays at the bottom of the sheet, which then never gets shorter.
  final Widget? bottom;

  /// Under what scrolls, always in sight: the button that saves (ADR-0065).
  final Widget? foot;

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
        if (foot != null)
          Padding(padding: const EdgeInsets.fromLTRB(0, 8, 0, 16), child: foot),
      ],
    ),
  );
}

/// The same sheet without a route of its own. [tall] is for a long list: it
/// opens part of the way and can be pulled up to the top. [answers] is for one
/// that fills in something for the sheet it is opened from: a swipe down goes
/// back there instead of closing both, or what was typed would be lost.
/// [stacks] is for a tool such as the calculator, which lies on top of the
/// sheet it works for instead of taking its place.
Future<T?> showSimpulSheet<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool tall = false,
  bool answers = false,
  bool stacks = false,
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
    answers: answers,
    stacks: stacks,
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
    final step = InSheet.of(context)?.step ?? false;
    final words = MaterialLocalizations.of(context);
    return Row(
      children: [
        Semantics(
          identifier: closeId,
          child: IconButton.filled(
            icon: Icon(step ? Icons.chevron_left : Icons.close),
            tooltip: step ? words.backButtonTooltip : words.closeButtonTooltip,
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
          ConfirmButton(
            id: confirmId!,
            label: confirmLabel,
            busy: busy,
            icon: confirmIcon,
            quiet: confirmQuiet,
            onPressed: onConfirm,
          ),
      ],
    );
  }
}

/// The round tick at the top right that saves what a sheet is about.
class ConfirmButton extends StatelessWidget {
  const ConfirmButton({
    super.key,
    required this.id,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.icon = Icons.check,
    this.quiet = false,
  });

  final String id;

  /// Read out and shown on a long press: there is only the icon to see.
  final String? label;

  /// Null while there is nothing to save.
  final VoidCallback? onPressed;
  final bool busy;
  final IconData icon;
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      identifier: id,
      child: IconButton.filled(
        icon: busy
            ? SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.onSurface,
                ),
              )
            : Icon(icon),
        tooltip: label,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(44),
          backgroundColor: quiet ? colors.surface : colors.onSurface,
          foregroundColor: quiet ? colors.onSurface : colors.surface,
          disabledBackgroundColor: colors.surface,
          disabledForegroundColor: colors.onSurfaceVariant,
        ),
        onPressed: onPressed,
      ),
    );
  }
}
