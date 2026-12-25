import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../streak/presentation/streak_art.dart';

/// How long the whole intro takes when frames come on time.
const splashDuration = Duration(milliseconds: 1700);

/// The part of the streak page's clock (2.8 s) that ties the knot.
const _tied = 0.6;

/// Shown while the session restores: a bead runs down a thread, the thread
/// ties the knot and goes, then the name settles in (ADR-0034).
/// `web/index.html` draws the same, a little quicker.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onDone, this.played = false});

  /// Called once, when the intro has played (at once with reduce motion).
  final VoidCallback onDone;

  /// The page has drawn the intro already: show how it ends.
  final bool played;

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
  late final _knot = _intro.drive(Tween(begin: 0.0, end: _tied));
  late final _name = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.72, 1, curve: Curves.easeOutCubic),
  );
  late final _clock = createTicker(_tick);
  var _last = Duration.zero;
  var _done = false;

  // A stall while the app starts (fonts, first paint on a slow phone) would
  // otherwise jump the intro to its end: one frame moves it by this much.
  static const _maxStep = Duration(milliseconds: 250);

  void _tick(Duration elapsed) {
    final step = elapsed - _last;
    _last = elapsed;
    _intro.value +=
        (step > _maxStep ? _maxStep : step).inMicroseconds /
        splashDuration.inMicroseconds;
    if (_intro.value >= 1) _finish();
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
    if (widget.played || MediaQuery.disableAnimationsOf(context)) {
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
      body: Semantics(
        label: name,
        child: ExcludeSemantics(
          child: Stack(
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: StreakArt.plain(
                      _knot,
                      from: theme.colorScheme.primary,
                      fromMiddle: -40,
                    ),
                  ),
                ),
              ),
              Align(
                child: Transform.translate(
                  offset: const Offset(0, 56),
                  child: FadeTransition(
                    opacity: _name,
                    child: SlideTransition(
                      position: _name.drive(
                        Tween(begin: const Offset(0, 0.25), end: Offset.zero),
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
    );
  }
}
