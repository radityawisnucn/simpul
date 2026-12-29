import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import 'cards_art.dart';

/// How long the whole intro takes when frames come on time.
const splashDuration = Duration(milliseconds: 2000);

/// With Reduce Motion the logo only fades in.
const splashFade = Duration(milliseconds: 250);

/// Shown while the session restores: cards go round, become one and tie into
/// the knot, then the name settles in (ADR-0068). A tap skips the rest once
/// the app is ready.
/// `web/index.html` draws the same, a little quicker.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onDone,
    this.played = false,
    this.ready,
  });

  /// Called once, when the intro has played or was skipped.
  final VoidCallback onDone;

  /// The page has drawn the intro already: show how it ends.
  final bool played;

  /// Whether there is somewhere to go yet; null is always.
  final bool Function()? ready;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Driven by [_clock], never by forward(): see [_tick].
  late final _intro = AnimationController(
    vsync: this,
    duration: splashDuration,
  );
  late final _name = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.78, 1, curve: Curves.easeOutCubic),
  );
  late final _clock = createTicker(_tick);
  var _last = Duration.zero;
  var _done = false;

  /// Tapped: go on as soon as the app is ready.
  var _skip = false;
  var _still = false;

  // A stall while the app starts (fonts, first paint on a slow phone) would
  // otherwise jump the intro to its end: one frame moves it by this much.
  static const _maxStep = Duration(milliseconds: 250);

  void _tick(Duration elapsed) {
    final step = elapsed - _last;
    _last = elapsed;
    _intro.value +=
        (step > _maxStep ? _maxStep : step).inMicroseconds /
        (_still ? splashFade : splashDuration).inMicroseconds;
    if (_intro.value >= 1 || _skip && (widget.ready?.call() ?? true)) {
      _finish();
    }
  }

  void _finish() {
    _clock.stop();
    if (_done) return;
    _done = true;
    widget.onDone();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (widget.played) {
      _intro.value = 1;
      _finish();
    } else if (!_done && !_clock.isActive) {
      _clock.start();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _name.dispose();
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = AppLocalizations.of(context).appTitle;
    return Scaffold(
      // The page colour, so the way to Welcome or Home is not a flash.
      backgroundColor: theme.scaffoldBackgroundColor,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: () => _skip = true,
        child: Semantics(
          label: name,
          child: ExcludeSemantics(
            child: FadeTransition(
              opacity: _still ? _intro : kAlwaysCompleteAnimation,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: CardsArt(
                          _still ? kAlwaysCompleteAnimation : _intro,
                          theme.colorScheme,
                          theme.scaffoldBackgroundColor,
                        ),
                      ),
                    ),
                  ),
                  Align(
                    child: Transform.translate(
                      offset: const Offset(0, 56),
                      child: FadeTransition(
                        opacity: _still ? kAlwaysCompleteAnimation : _name,
                        child: SlideTransition(
                          position: (_still ? kAlwaysCompleteAnimation : _name)
                              .drive(
                                Tween(
                                  begin: const Offset(0, 0.25),
                                  end: Offset.zero,
                                ),
                              ),
                          child: Text(
                            name,
                            textScaler: TextScaler.noScaling,
                            style: theme.textTheme.headlineLarge,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
