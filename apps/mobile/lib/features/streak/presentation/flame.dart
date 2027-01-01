import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../domain/streak.dart';
import 'knot_flame.dart';
import 'streak_art.dart' show FlameBurst;

/// On what is light in light mode and dark in dark mode; the blue and the two
/// purples are the exception to "one purple" (ADR-0055).
Color flameColor(StreakLevel level, Brightness mode) => switch ((level, mode)) {
  (StreakLevel.spark, Brightness.light) => Palet.dataLangit,
  (StreakLevel.spark, Brightness.dark) => WarnaDark.tileLangit,
  (StreakLevel.flame, Brightness.light) => Palet.amethyst300,
  (StreakLevel.flame, Brightness.dark) => Palet.amethyst200,
  (_, Brightness.light) => Palet.amethyst600,
  (_, Brightness.dark) => Palet.amethyst400,
};

/// How far the tongues of a level reach, 0 to 1.
double flameGrown(StreakLevel level) => switch (level) {
  StreakLevel.spark => 0,
  StreakLevel.flame => 0.55,
  _ => 1,
};

/// A clock that burns down: the flicker is strongest just after [stir] and has
/// stopped when it ends, so nothing on a page moves for ever (ADR-0058).
class FireClock extends AnimationController {
  FireClock({
    required super.vsync,
    super.duration = const Duration(milliseconds: 4500),
    this.waves = 4,
  }) : super(value: 1);

  /// How often the flicker comes round.
  final int waves;
  var _phase = 0.0;

  void stir() {
    // Goes on from where it is, or a second touch would make it jump.
    _phase = phase;
    forward(from: 0);
  }

  double get phase => (_phase + value * waves) % 1;

  double get life =>
      math.min(1, value / 0.06) * math.pow(1 - value, 0.8).toDouble();
}

/// The knot on fire at a [level], larger from one level to the next inside a
/// box of one [size]. Not [lit]: the bare thread, in the text colour.
class Flame extends StatelessWidget {
  const Flame({
    super.key,
    required this.level,
    required this.size,
    this.lit = true,
    this.on,
    this.fire,
    this.catching,
  });

  /// Null draws the first one.
  final StreakLevel? level;
  final double size;
  final bool lit;

  /// How light the ground is; null follows the theme.
  final Brightness? on;

  /// Null stands still.
  final FireClock? fire;

  /// 0 to 1 while it lights from the foot up.
  final Animation<double>? catching;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = level ?? StreakLevel.spark;
    return CustomPaint(
      size: Size.square(size),
      painter: _FlamePainter(
        l,
        lit ? flameColor(l, on ?? theme.brightness) : null,
        theme.colorScheme.onSurface,
        fire,
        catching,
      ),
    );
  }
}

class _FlamePainter extends CustomPainter {
  _FlamePainter(this.level, this.color, this.line, this.fire, this.catching)
    : super(repaint: Listenable.merge([fire, catching]));

  final StreakLevel level;

  /// Null: only the thread, in [line].
  final Color? color;
  final Color line;
  final FireClock? fire;
  final Animation<double>? catching;

  @override
  void paint(Canvas canvas, Size size) {
    final grown = flameGrown(level);
    final path = KnotFlame.path(
      grown: grown,
      t: fire?.phase ?? 0,
      life: fire?.life ?? 0,
    );
    final box = Offset.zero & size;
    final scale = size.height / 128;
    // Every flame stands on the same ground.
    void place() => canvas
      ..translate(size.width / 2, size.height * 0.98)
      ..scale(scale);
    // The thread keeps its weight to the eye at any size.
    final weight = math.max(6.0, 1.15 / scale);
    Paint thread(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = weight;

    final fill = color;
    final lit = fill == null ? 0.0 : (catching?.value ?? 1).clamp(0.0, 1.0);
    if (lit < 1) {
      canvas.save();
      place();
      canvas
        ..drawPath(path, thread(line)..strokeWidth = weight * 1.3)
        ..restore();
    }
    if (fill == null || lit == 0) return;
    // In a layer of its own: the thread is cut out of the fire.
    canvas.saveLayer(box.inflate(size.width * 0.2), Paint());
    if (lit < 1) {
      canvas.clipRect(
        Rect.fromLTRB(
          -size.width,
          size.height * (1 - lit),
          size.width * 2,
          size.height * 1.2,
        ),
      );
    }
    place();
    canvas.drawPath(path, Paint()..color = fill);
    if (level == StreakLevel.star) {
      // The loop in the middle glows.
      canvas.drawPath(KnotFlame.heart, Paint()..color = Palet.amethyst100);
    }
    canvas
      ..drawPath(path, thread(Palet.putih)..blendMode = BlendMode.clear)
      ..restore();
  }

  @override
  bool shouldRepaint(_FlamePainter old) =>
      old.level != level ||
      old.color != color ||
      old.line != line ||
      old.fire != fire ||
      old.catching != catching;
}

/// The flame of today on Home. It flickers when it comes into view, lights
/// from the foot up when today gets its first record, and throws a ring when
/// [waits] says that a new level is to be seen.
class LiveFlame extends StatefulWidget {
  const LiveFlame({
    super.key,
    required this.level,
    required this.size,
    required this.lit,
    required this.waits,
    required this.onCatch,
  });

  final StreakLevel? level;
  final double size;
  final bool lit;
  final bool waits;

  /// It has just been lit.
  final VoidCallback onCatch;

  @override
  State<LiveFlame> createState() => _LiveFlameState();
}

class _LiveFlameState extends State<LiveFlame> with TickerProviderStateMixin {
  late final _fire = FireClock(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
    waves: 2,
  );
  late final _catch = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: 1,
  );
  late final _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: 1,
  );
  late final _catching = CurvedAnimation(
    parent: _catch,
    curve: Curves.easeOutCubic,
  );
  var _begun = false;

  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_begun) return;
    _begun = true;
    if (_still || !widget.lit) return;
    _fire.stir();
    if (widget.waits) _ring.forward(from: 0);
  }

  @override
  void didUpdateWidget(LiveFlame old) {
    super.didUpdateWidget(old);
    final caught = widget.lit && !old.lit;
    if (caught) widget.onCatch();
    if (_still) return;
    if (caught) {
      _catch.forward(from: 0);
      _fire.stir();
    }
    if (widget.lit && widget.waits && (caught || !old.waits)) {
      _ring.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _fire.dispose();
    _catching.dispose();
    _catch.dispose();
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: _ring,
      builder: (context, child) => CustomPaint(
        painter: FlameBurst(
          _ring.value,
          flameColor(widget.level ?? StreakLevel.spark, theme.brightness),
        ),
        child: child,
      ),
      child: Flame(
        level: widget.level,
        size: widget.size,
        lit: widget.lit,
        fire: _fire,
        catching: _catching,
      ),
    );
  }
}
