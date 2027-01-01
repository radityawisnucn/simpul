import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../semantics_ids.dart';
import 'motion.dart';
import 'row_card.dart';
import 'tokens.dart';

/// A first load: [child] is the shape of what is coming, drawn with [Bone]s.
/// After [patience] it gives way to a message with a retry (ADR-0057). For
/// reads only; a reload over data shows the data. Another thing to load needs
/// another key, or it would share the time of the last one.
class Loading extends StatefulWidget {
  const Loading({
    super.key,
    required this.onRetry,
    required this.child,
    this.id,
    this.label,
    this.ink,
  });

  static const patience = Duration(seconds: 7);

  /// Asks again; the skeleton is back at once.
  final VoidCallback onRetry;
  final Widget child;
  final String? id;

  /// What a screen reader hears; null is "Loading".
  final String? label;

  /// The colour of words, on a ground that is not the theme's.
  final Color? ink;

  @override
  State<Loading> createState() => _LoadingState();
}

class _LoadingState extends State<Loading> with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  Timer? _timer;
  var _slow = false;

  @override
  void initState() {
    super.initState();
    _wait();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _shine();
  }

  void _shine() {
    if (_slow || MediaQuery.disableAnimationsOf(context)) {
      _sweep.stop();
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  void _wait() => _timer = Timer(Loading.patience, () {
    setState(() => _slow = true);
    _shine();
  });

  void _retry() {
    setState(() => _slow = false);
    _shine();
    _wait();
    widget.onRetry();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ink = widget.ink;
    if (_slow) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              identifier: SemanticsIds.loadingSlowText,
              container: true,
              liveRegion: true,
              child: Text(
                l10n.loadingSlow,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium!.copyWith(color: ink),
              ),
            ),
            Semantics(
              identifier: SemanticsIds.loadingRetryButton,
              container: true,
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: ink),
                onPressed: _retry,
                child: Text(l10n.moneyRetry),
              ),
            ),
          ],
        ),
      );
    }
    final dark = theme.brightness == Brightness.dark;
    return Semantics(
      identifier: widget.id,
      container: true,
      liveRegion: true,
      label: widget.label ?? l10n.loading,
      excludeSemantics: true,
      child: _Light(
        sweep: _sweep,
        ground: () => context.findRenderObject() as RenderBox?,
        base:
            ink?.withValues(alpha: 0.16) ??
            (dark ? WarnaDark.surfaceAlt : Warna.line),
        // Two steps up, not white: it should be felt more than seen.
        lit:
            ink?.withValues(alpha: 0.32) ??
            (dark ? Palet.batu700 : Palet.batu50),
        child: widget.child,
      ),
    );
  }
}

/// The light all bones of a [Loading] share.
class _Light extends InheritedWidget {
  const _Light({
    required this.sweep,
    required this.ground,
    required this.base,
    required this.lit,
    required super.child,
  });

  final Animation<double> sweep;

  /// What the light moves over; found when painting.
  final RenderBox? Function() ground;
  final Color base;
  final Color lit;

  @override
  bool updateShouldNotify(_Light old) => old.base != base || old.lit != lit;
}

/// One grey shape of a skeleton. Without a [width] as wide as there is room.
class Bone extends StatelessWidget {
  const Bone({super.key, this.width, this.height = 14, this.radius = 7});

  const Bone.circle(double size, {super.key})
    : width = size,
      height = size,
      radius = size / 2;

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _BonePainter(
      context.dependOnInheritedWidgetOfExactType<_Light>()!,
      context,
      radius,
    ),
    child: SizedBox(width: width ?? double.infinity, height: height),
  );
}

class _BonePainter extends CustomPainter {
  _BonePainter(this.light, this.context, this.radius)
    : super(repaint: light.sweep);

  final _Light light;
  final BuildContext context;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = light.base;
    final ground = light.ground();
    if (light.sweep.isAnimating && ground != null && ground.hasSize) {
      final at = (context.findRenderObject()! as RenderBox).localToGlobal(
        Offset.zero,
        ancestor: ground,
      );
      // From beyond the left edge to beyond the right one.
      final wide = ground.size.width;
      final x = (light.sweep.value * 2.2 - 0.9) * wide - at.dx;
      paint.shader = LinearGradient(
        colors: [light.base, light.lit, light.base],
        stops: const [0.15, 0.5, 0.85],
        transform: const GradientRotation(0.2),
      ).createShader(Rect.fromLTWH(x, -at.dy, wide * 0.8, wide * 0.8));
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      paint,
    );
  }

  @override
  bool shouldRepaint(_BonePainter old) =>
      old.light != light || old.radius != radius;
}

/// The end of a list with more to come: a bar first, then the shape of the
/// rows, until they take its place (ADR-0075). Coming on screen asks for them;
/// it asks on every rebuild too, so a page without a row to show, or a reload,
/// goes on by itself: asking twice for one page must do nothing. The page
/// after it needs another key, to begin with the bar again.
class NextPage extends StatefulWidget {
  const NextPage({super.key, required this.onShow});

  final VoidCallback onShow;

  @override
  State<NextPage> createState() => _NextPageState();
}

class _NextPageState extends State<NextPage> {
  Timer? _bar;

  @override
  void initState() {
    super.initState();
    _bar = Timer(const Duration(milliseconds: 280), () => setState(() {}));
    _ask();
  }

  @override
  void didUpdateWidget(NextPage old) {
    super.didUpdateWidget(old);
    _ask();
  }

  @override
  void dispose() {
    _bar?.cancel();
    super.dispose();
  }

  void _ask() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) widget.onShow();
  });

  @override
  Widget build(BuildContext context) {
    final rows = MediaQuery.disableAnimationsOf(context) || !_bar!.isActive;
    return SmoothSize(
      child: AnimatedSwitcher(
        duration: motionOf(context),
        child: rows
            ? Loading(onRetry: widget.onShow, child: const SkeletonRows(3))
            : const ExcludeSemantics(
                child: SizedBox(
                  width: 72,
                  height: 40,
                  child: Center(
                    child: LinearProgressIndicator(
                      minHeight: 4,
                      borderRadius: BorderRadius.all(Radius.circular(2)),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

/// A card of rows to come: a mark, two lines, an amount.
class SkeletonRows extends StatelessWidget {
  const SkeletonRows(this.count, {super.key, this.mark = true});

  final int count;
  final bool mark;

  @override
  Widget build(BuildContext context) => RowCard(
    children: [
      for (var i = 0; i < count; i++)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            spacing: 12,
            children: [
              if (mark) const Bone(width: 40, height: 40, radius: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    // Not every name is as long.
                    FractionallySizedBox(
                      widthFactor: const [0.7, 0.5, 0.6][i % 3],
                      child: const Bone(),
                    ),
                    if (mark)
                      const FractionallySizedBox(
                        widthFactor: 0.4,
                        child: Bone(height: 10, radius: 5),
                      ),
                  ],
                ),
              ),
              const Bone(width: 72),
            ],
          ),
        ),
    ],
  );
}

/// A card with a line and a figure to come, and [children] under them.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key, this.children = const []});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SimpulCard(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const Bone(width: 96, height: 10, radius: 5),
          const Bone(width: 176, height: 26, radius: 10),
          ...children,
        ],
      ),
    ),
  );
}
