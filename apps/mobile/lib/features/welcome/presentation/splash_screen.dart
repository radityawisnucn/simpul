import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/design/svg_path.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'knot_art.dart';

/// How long the whole intro takes when frames come on time.
const splashDuration = Duration(milliseconds: 1700);

// Milliseconds into the intro: dots, threads, knot, centre dot, wordmark.
const _dotsAt = 0.0;
const _dotStagger = 40.0;
const _threadsAt = 120.0;
const _threadStagger = 90.0;
const _threadSpan = 560.0;
const _knotAt = 760.0;
const _knotEnd = 1300.0;
const _centreAt = 1200.0;
const _wordmarkAt = 1250.0;

// Paths measured once; each thread starts at its dot.
final _threads = [
  for (final t in [
    KnotPaths.wallet,
    KnotPaths.pocket,
    KnotPaths.budget,
    KnotPaths.asset,
  ])
    svgPath(t.$2).shift(t.$1).computeMetrics().first,
];
final _knot = svgPath(
  KnotPaths.knot.$2,
).shift(KnotPaths.knot.$1).computeMetrics().first;
// Where the four threads cross inside the knot.
final _knotCentre = KnotPaths.knot.$1 + const Offset(41, 38);

/// Shown while the session restores: four threads are drawn and tied into the
/// welcome knot, then the name settles in.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onDone});

  /// Called once, when the intro has played (at once with reduce motion).
  final VoidCallback onDone;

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

  Animation<double> _wordmark(Curve curve) => CurvedAnimation(
    parent: _intro,
    curve: Interval(
      _wordmarkAt / splashDuration.inMilliseconds,
      1,
      curve: curve,
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
      _finish();
    } else if (!_done && !_clock.isActive) {
      _clock.start();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onPrimary;
    final name = AppLocalizations.of(context).appTitle;
    return Scaffold(
      backgroundColor: theme.colorScheme.primary,
      body: Semantics(
        label: name,
        child: ExcludeSemantics(
          child: Center(
            // Narrow phones and large text scale the whole drawing down.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RepaintBoundary(
                      child: CustomPaint(
                        size: KnotArt.size,
                        painter: _SplashPainter(_intro, ink),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FadeTransition(
                      opacity: _wordmark(Curves.easeOutCubic),
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, 0.25),
                          end: Offset.zero,
                        ).animate(_wordmark(Curves.easeOutCubic)),
                        child: Text(
                          name,
                          style: theme.textTheme.displaySmall!.copyWith(
                            color: ink,
                            fontWeight: FontWeight.w700,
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
      ),
    );
  }
}

class _SplashPainter extends CustomPainter {
  _SplashPainter(this.intro, this.ink) : super(repaint: intro);

  final Animation<double> intro;
  final Color ink;

  // Ink strength per thread; the knot stays at full strength.
  static const _strength = [1.0, 0.85, 0.7, 0.55];

  /// 0 before [from], 1 after [to] (milliseconds), eased by [curve].
  double _span(double from, double to, [Curve curve = Curves.linear]) {
    final ms = intro.value * splashDuration.inMilliseconds;
    return curve.transform(((ms - from) / (to - from)).clamp(0, 1));
  }

  @override
  void paint(Canvas canvas, Size size) {
    Paint stroke(double alpha, double width) => Paint()
      ..color = ink.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Threads settle back once the knot takes over.
    final settle = 1 - 0.4 * _span(_knotAt, _knotEnd);
    for (var i = 0; i < _threads.length; i++) {
      final thread = _threads[i];
      final alpha = _strength[i] * settle;
      final dot = _span(
        _dotsAt + i * _dotStagger,
        _dotsAt + i * _dotStagger + 120,
        Curves.easeOutBack,
      );
      final drawn = _span(
        _threadsAt + i * _threadStagger,
        _threadsAt + i * _threadStagger + _threadSpan,
        Curves.easeInOutCubic,
      );
      if (drawn > 0) {
        canvas.drawPath(
          thread.extractPath(0, thread.length * drawn),
          stroke(alpha, 3),
        );
      }
      canvas.drawCircle(
        thread.getTangentForOffset(0)!.position,
        5 * dot,
        Paint()..color = ink.withValues(alpha: alpha),
      );
    }

    final tied = _span(_knotAt, _knotEnd, Curves.easeOutCubic);
    if (tied > 0) {
      canvas.drawPath(_knot.extractPath(0, _knot.length * tied), stroke(1, 4));
    }

    final centre = _span(_centreAt, _centreAt + 300, Curves.easeOutBack);
    if (centre > 0) {
      canvas.drawCircle(_knotCentre, 7 * centre, Paint()..color = ink);
      final ring = _span(_centreAt, _centreAt + 300, Curves.easeOut);
      canvas.drawCircle(
        _knotCentre,
        lerpDouble(10, 22, ring)!,
        stroke(0.35 * (1 - ring), 2),
      );
    }
  }

  @override
  bool shouldRepaint(_SplashPainter old) => old.ink != ink;
}
