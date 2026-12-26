import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/loading.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/quiet_tap.dart';
import '../../../core/semantics_ids.dart';
import '../../../core/sound.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../report/presentation/trend_card.dart' show Month;
import '../domain/streak.dart';
import 'flame.dart';
import 'streak_art.dart';
import 'streak_provider.dart';
import 'streak_seen.dart';

/// Days in a row with something recorded (ADR-0032): the count, this week,
/// and a calendar of every recorded day.
class StreakScreen extends ConsumerStatefulWidget {
  const StreakScreen({super.key});

  @override
  ConsumerState<StreakScreen> createState() => _StreakScreenState();
}

enum _Step { waiting, lit, done }

class _StreakScreenState extends ConsumerState<StreakScreen>
    with TickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  late final _heat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final _fire = FireClock(vsync: this);
  late final _rise = AnimationController(vsync: this);
  final _scroll = ScrollController();

  /// What the flame shows: the level celebrated last until it goes up.
  StreakLevel? _was;
  StreakLevel? _now;
  var _step = _Step.waiting;

  /// The pulls and the burst that were felt.
  var _felt = 0;
  var _wentUp = false;
  final _month0 = currentMonth();
  late Month _month = _month0;

  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _rise.addListener(_feel);
  }

  /// Lights the knot once it is tied and the streak is known, and takes it up
  /// a level when one waits (ADR-0058).
  void _advance() {
    final streak = ref.read(streakProvider(_month0)).value;
    final seen = ref.read(streakSeenProvider);
    if (streak == null || seen == null) return;
    final level = StreakLevel.of(streak.current);
    if (_step == _Step.waiting && _clock.value >= 0.44) {
      final waits = levelWaits(seen, level);
      _step = waits ? _Step.lit : _Step.done;
      setState(() {
        _now = level;
        _was = waits ? seen.level : level;
      });
      if (!waits) ref.read(streakSeenProvider.notifier).set(level);
      if (_was != null) {
        _still ? _heat.value = 1 : _heat.forward();
        _stir();
      }
    }
    if (_step == _Step.lit && _clock.value >= 0.8) {
      _step = _Step.done;
      ref.read(streakSeenProvider.notifier).set(level);
      // Each level sounds a little higher, and moves as much faster.
      final rate = const [1.0, 1.122, 1.26, 1.335][level!.index];
      if (ref.read(soundOnProvider)) {
        ref.read(soundPlayerProvider).play(Sounds.streakUp, rate: rate);
      }
      if (_still) {
        HapticFeedback.heavyImpact();
        _rise.value = 1;
        setState(() => _wentUp = true);
      } else {
        _rise
          ..duration = Duration(milliseconds: 1600 ~/ rate)
          ..forward();
      }
    }
  }

  void _feel() {
    const at = [0.0, StreakFire.burst / 3, StreakFire.burst * 2 / 3];
    if (_still) return;
    if (_felt < at.length && _rise.value >= at[_felt]) {
      _felt++;
      HapticFeedback.selectionClick();
    } else if (_felt == at.length && _rise.value >= StreakFire.burst) {
      _felt++;
      HapticFeedback.heavyImpact();
      _stir();
      setState(() => _wentUp = true);
    }
  }

  void _poke() {
    HapticFeedback.lightImpact();
    _stir();
  }

  void _stir() {
    if (!_still) _fire.stir();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_clock.isAnimating || _clock.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.value = 1;
      // Not while the tree is being built.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _advance();
      });
    } else {
      _clock
        ..addListener(_advance)
        ..forward();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _heat.dispose();
    _fire.dispose();
    _rise.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final dark = theme.brightness == Brightness.dark;
    final async = ref.watch(streakProvider(_month0));
    final streak = async.value;
    // Either can come after the opening has played.
    void later(Object? _, Object? _) {
      if (!_clock.isAnimating) _advance();
    }

    ref
      ..listen<Object?>(streakProvider(_month0), later)
      ..listen<Object?>(streakSeenProvider, later)
      // Known by the time the flame goes up.
      ..watch(soundOnProvider);
    final from = dark ? Palet.amethyst900 : Palet.amethyst800;
    final to = dark ? Palet.amethyst950 : Palet.amethyst900;

    Widget reveal(double at, Widget child) => AnimatedBuilder(
      animation: _clock,
      builder: (context, child) {
        final v = span(_clock.value, at, at + 0.14);
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - v)),
            child: child,
          ),
        );
      },
      child: child,
    );

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: CustomPaint(
          painter: StreakArt(
            _clock,
            from: from,
            to: to,
            scroll: _scroll,
            burning: StreakFire(
              heat: _heat,
              fire: _fire,
              rise: _rise,
              was: _was,
              now: _now,
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: SimpulPage.maxWidth,
                ),
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    controller: _scroll,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    2,
                                    16,
                                    0,
                                  ),
                                  child: Semantics(
                                    identifier: SemanticsIds.streakBackButton,
                                    child: IconButton.filled(
                                      icon: const Icon(Icons.chevron_left),
                                      tooltip: l10n.back,
                                      style: IconButton.styleFrom(
                                        fixedSize: const Size.square(44),
                                        backgroundColor:
                                            theme.colorScheme.surface,
                                        foregroundColor:
                                            theme.colorScheme.onSurface,
                                      ),
                                      onPressed: () => context.canPop()
                                          ? context.pop()
                                          : context.go('/home'),
                                    ),
                                  ),
                                ),
                              ),
                              // The knot is painted behind this gap.
                              SizedBox(
                                height:
                                    StreakArt.centre +
                                    44 -
                                    MediaQuery.paddingOf(
                                      context,
                                    ).top.clamp(0, 80),
                                child: _now == null
                                    ? null
                                    : Center(
                                        child: Semantics(
                                          identifier:
                                              SemanticsIds.streakFlameButton,
                                          button: true,
                                          label: l10n.streakStir,
                                          onTap: _poke,
                                          child: QuietTap(
                                            onTap: _poke,
                                            builder: (context, focused) =>
                                                Container(
                                                  width: 150,
                                                  decoration: focused
                                                      ? BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                24,
                                                              ),
                                                          border: Border.all(
                                                            color: Palet.putih,
                                                            width: 2,
                                                          ),
                                                        )
                                                      : null,
                                                ),
                                          ),
                                        ),
                                      ),
                              ),
                              if (streak != null)
                                ..._count(l10n, text, streak, reveal)
                              else if (async.isLoading)
                                Loading(
                                  ink: Palet.putih,
                                  onRetry: () =>
                                      ref.invalidate(streakProvider(_month0)),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    child: Column(
                                      spacing: 14,
                                      children: [
                                        Bone(width: 88, height: 56, radius: 16),
                                        Bone(width: 140, height: 20),
                                        Bone(height: 118, radius: 24),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                _Failed(
                                  onRetry: () =>
                                      ref.invalidate(streakProvider(_month0)),
                                ),
                              const SizedBox(height: 24),
                            ],
                          ),
                          if (streak != null)
                            reveal(
                              0.78,
                              _Panel(
                                streak: streak,
                                month: _month,
                                latest: _month0,
                                onMonth: (m) => setState(() => _month = m),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _count(
    AppLocalizations l10n,
    TextTheme text,
    Streak streak,
    Widget Function(double at, Widget child) reveal,
  ) {
    const ink = Palet.putih;
    return [
      Semantics(
        container: true,
        identifier: SemanticsIds.streakCountText,
        label: l10n.streakDays(streak.current),
        excludeSemantics: true,
        child: reveal(
          0.42,
          Column(
            children: [
              AnimatedBuilder(
                animation: _clock,
                builder: (context, _) => Text(
                  '${(streak.current * span(_clock.value, 0.44, 0.66)).round()}',
                  style: text.displayLarge!.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
              ),
              Text(
                l10n.streakUnit(streak.current),
                style: text.headlineSmall!.copyWith(color: ink),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8),
      reveal(
        0.48,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Semantics(
            identifier: _wentUp ? SemanticsIds.streakLevelText : null,
            liveRegion: _wentUp,
            child: Text(
              _wentUp
                  ? (_now == StreakLevel.spark
                        ? l10n.streakLit
                        : l10n.streakLevelUp)
                  : streak.recordedToday
                  ? l10n.streakDone
                  : streak.current > 0
                  ? l10n.streakKeep
                  : l10n.streakStart,
              textAlign: TextAlign.center,
              style: text.bodyLarge!.copyWith(color: Warna.onHeroSub),
            ),
          ),
        ),
      ),
      const SizedBox(height: 20),
      reveal(
        0.52,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _Week(
            streak: streak,
            clock: _clock,
            fire: _fire,
            // The way to the next one starts over with the burst.
            level: _wentUp ? null : _was,
          ),
        ),
      ),
      if (!streak.recordedToday) ...[
        const SizedBox(height: 16),
        reveal(
          0.7,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Semantics(
              identifier: SemanticsIds.streakRecordButton,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: ink,
                  foregroundColor: Palet.tinta,
                ),
                onPressed: () => context.push('/add'),
                child: Text(l10n.streakRecord),
              ),
            ),
          ),
        ),
      ],
    ];
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      spacing: 12,
      children: [
        Semantics(
          identifier: SemanticsIds.streakErrorText,
          liveRegion: true,
          child: Text(
            l10n.streakFailed,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge!.copyWith(color: Palet.putih),
          ),
        ),
        Semantics(
          identifier: SemanticsIds.streakRetryButton,
          child: TextButton(
            style: TextButton.styleFrom(foregroundColor: Palet.putih),
            onPressed: onRetry,
            child: Text(l10n.moneyRetry),
          ),
        ),
      ],
    );
  }
}

/// Monday to Sunday; each recorded day pops its flame in turn.
class _Week extends StatelessWidget {
  const _Week({
    required this.streak,
    required this.clock,
    required this.fire,
    required this.level,
  });

  final Streak streak;
  final Animation<double> clock;
  final FireClock fire;

  /// The one that is still shown before it goes up; null is that of today.
  final StreakLevel? level;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = streak.today;
    final monday = DateTime(
      today.year,
      today.month,
      today.day - today.weekday + 1,
    );
    final days = [
      for (var i = 0; i < 7; i++)
        DateTime(monday.year, monday.month, monday.day + i),
    ];
    return Semantics(
      identifier: SemanticsIds.streakWeekCard,
      container: true,
      explicitChildNodes: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
        decoration: BoxDecoration(
          color: Palet.putih.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          spacing: 14,
          children: [
            AnimatedBuilder(
              animation: clock,
              builder: (context, _) => Row(
                children: [
                  for (final (i, d) in days.indexed)
                    Expanded(
                      child: _WeekDay(
                        date: d,
                        label: l10n.localeName,
                        level: StreakLevel.of(streak.runAt(d)),
                        fire: fire,
                        before: i > 0 && streak.days.contains(days[i - 1]),
                        after: i < 6 && streak.days.contains(days[i + 1]),
                        today: d == today,
                        at: span(
                          clock.value,
                          0.6 + i * 0.045,
                          0.72 + i * 0.045,
                          Curves.linear,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (level ?? StreakLevel.of(streak.current) case final level?
                when level.next != null)
              _Next(level: level, days: streak.current),
          ],
        ),
      ),
    );
  }
}

/// From the flame of now to the next one.
class _Next extends StatelessWidget {
  const _Next({required this.level, required this.days});

  final StreakLevel level;
  final int days;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final next = level.next!;
    // Zero for a moment, until the flame goes up.
    final left = math.max<int>(0, next.from - days);
    Widget flame(StreakLevel l) => Container(
      width: 28,
      height: 28,
      padding: const EdgeInsets.all(5),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Palet.putih,
      ),
      child: Flame(level: l, size: 18, on: Brightness.light),
    );
    return Semantics(
      identifier: SemanticsIds.streakNextText,
      container: true,
      label: l10n.streakNextLabel(left),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          spacing: 10,
          children: [
            flame(level),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: TweenAnimationBuilder(
                  key: ValueKey(level),
                  tween: Tween<double>(
                    begin: 0,
                    end: math.min(
                      1,
                      (days - level.from) / (next.from - level.from),
                    ),
                  ),
                  duration: Duration(
                    milliseconds: MediaQuery.disableAnimationsOf(context)
                        ? 0
                        : 900,
                  ),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => LinearProgressIndicator(
                    value: value,
                    minHeight: 6,
                    color: Palet.putih,
                    backgroundColor: Palet.putih.withValues(alpha: 0.2),
                  ),
                ),
              ),
            ),
            Text(
              l10n.streakNext(left),
              style: Theme.of(
                context,
              ).textTheme.labelMedium!.copyWith(color: Palet.putih),
            ),
            flame(next),
          ],
        ),
      ),
    );
  }
}

class _WeekDay extends StatelessWidget {
  const _WeekDay({
    required this.date,
    required this.label,
    required this.level,
    required this.fire,
    required this.before,
    required this.after,
    required this.today,
    required this.at,
  });

  final DateTime date;
  final String label;

  /// The flame of the day; null when nothing was recorded on it.
  final StreakLevel? level;
  final FireClock fire;
  final bool before;
  final bool after;
  final bool today;

  /// 0..1 of this day's pop.
  final double at;

  static const _size = 36.0;

  @override
  Widget build(BuildContext context) {
    const ink = Palet.putih;
    final done = level != null;
    final l10n = AppLocalizations.of(context);
    final join = ink.withValues(alpha: 0.2 * at);
    return Semantics(
      container: true,
      label: _dayLabel(l10n, date, done),
      excludeSemantics: true,
      child: Column(
        spacing: 8,
        children: [
          Text(
            DateFormat.E(label).format(date),
            textScaler: TextScaler.noScaling,
            style: Theme.of(context).textTheme.labelMedium!.copyWith(
              color: today ? ink : Warna.onHeroSub,
              fontWeight: today ? FontWeight.w700 : null,
            ),
          ),
          SizedBox(
            height: _size,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                if (done)
                  Row(
                    children: [
                      for (final on in [before, after])
                        Expanded(
                          child: Container(
                            height: _size,
                            color: on ? join : null,
                          ),
                        ),
                    ],
                  ),
                Container(
                  width: _size,
                  height: _size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ink.withValues(alpha: 0.16),
                    border: today && !done
                        ? Border.all(color: ink, width: 2)
                        : null,
                  ),
                ),
                if (done) ...[
                  CustomPaint(
                    size: const Size.square(_size),
                    painter: FlameBurst(at, ink),
                  ),
                  Transform.scale(
                    scale: at == 0 ? 0 : Curves.easeOutBack.transform(at),
                    child: Container(
                      width: _size,
                      height: _size,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: ink,
                      ),
                      child: Flame(
                        level: level,
                        size: 26,
                        on: Brightness.light,
                        fire: fire,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _dayLabel(AppLocalizations l10n, DateTime date, bool done) {
  final day = DateFormat.MMMMEEEEd(l10n.localeName).format(date);
  return done ? l10n.streakDayDone(day) : l10n.streakDayNone(day);
}

/// The light sheet at the bottom: totals and a month of recorded days.
class _Panel extends ConsumerWidget {
  const _Panel({
    required this.streak,
    required this.month,
    required this.latest,
    required this.onMonth,
  });

  final Streak streak;
  final Month month;
  final Month latest;
  final ValueChanged<Month> onMonth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final async = ref.watch(streakProvider(month));
    final days = async.value?.days ?? const <DateTime>{};
    final first = DateTime(month.$1, month.$2);
    final start = DateTime(month.$1, month.$2, 2 - first.weekday);
    final count = DateTime(month.$1, month.$2 + 1, 0).day;
    final weeks = (first.weekday - 1 + count + 6) ~/ 7;

    void step(int by) {
      final d = DateTime(month.$1, month.$2 + by);
      onMonth((d.year, d.month));
    }

    Widget arrow(String id, IconData icon, String tip, VoidCallback? onTap) =>
        Semantics(
          identifier: id,
          child: IconButton(icon: Icon(icon), tooltip: tip, onPressed: onTap),
        );

    Widget figure(String id, int value, String label) => Expanded(
      child: Semantics(
        container: true,
        identifier: id,
        child: Column(
          children: [
            Text('$value', style: theme.textTheme.headlineSmall),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );

    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        24,
        12,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              figure(
                SemanticsIds.streakTotalText,
                streak.total,
                l10n.streakTotal,
              ),
              figure(
                SemanticsIds.streakLongestText,
                streak.longest,
                l10n.streakLongest,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              arrow(
                SemanticsIds.streakPrevButton,
                Icons.chevron_left,
                l10n.reportPrevMonth,
                () => step(-1),
              ),
              Expanded(
                child: Text(
                  DateFormat.yMMMM(l10n.localeName).format(first),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              arrow(
                SemanticsIds.streakNextButton,
                Icons.chevron_right,
                l10n.reportNextMonth,
                month == latest ? null : () => step(1),
              ),
            ],
          ),
          if (async.hasError && !async.hasValue)
            Semantics(
              identifier: SemanticsIds.streakMonthRetryButton,
              child: TextButton(
                onPressed: () => ref.invalidate(streakProvider(month)),
                child: Text(l10n.moneyRetry),
              ),
            )
          else if (!async.hasValue)
            // Days not known are not days without a record.
            Loading(
              key: ValueKey(month),
              onRetry: () => ref.invalidate(streakProvider(month)),
              child: Column(
                spacing: 6,
                children: [
                  const SizedBox(height: 18),
                  for (var w = 0; w < weeks; w++)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        for (var i = 0; i < 7; i++) const Bone.circle(36),
                      ],
                    ),
                ],
              ),
            )
          else ...[
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Text(
                        DateFormat.E(l10n.localeName).format(
                          DateTime(start.year, start.month, start.day + i),
                        ),
                        textAlign: TextAlign.center,
                        textScaler: TextScaler.noScaling,
                        style: theme.textTheme.labelSmall!.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            for (var w = 0; w < weeks; w++)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: _MonthDay(
                          date: DateTime(
                            start.year,
                            start.month,
                            start.day + w * 7 + i,
                          ),
                          month: month.$2,
                          days: days,
                          today: streak.today,
                          first: i == 0,
                          last: i == 6,
                          delay: w * 7 + i,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _MonthDay extends StatelessWidget {
  const _MonthDay({
    required this.date,
    required this.month,
    required this.days,
    required this.today,
    required this.first,
    required this.last,
    required this.delay,
  });

  final DateTime date;
  final int month;
  final Set<DateTime> days;
  final DateTime today;
  final bool first;
  final bool last;
  final int delay;

  static const _size = 36.0;

  @override
  Widget build(BuildContext context) {
    if (date.month != month) return const SizedBox(height: _size);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final done = days.contains(date);
    // Joined to a neighbour of the same row and month only.
    bool on(int by) {
      final d = DateTime(date.year, date.month, date.day + by);
      return d.month == month && days.contains(d);
    }

    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      container: true,
      identifier: '${SemanticsIds.streakDayItem}.${date.day}',
      label: _dayLabel(l10n, date, done),
      excludeSemantics: true,
      child: SizedBox(
        height: _size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (done)
              Row(
                children: [
                  for (final join in [!first && on(-1), !last && on(1)])
                    Expanded(
                      child: Container(
                        height: _size,
                        color: join ? colors.primaryContainer : null,
                      ),
                    ),
                ],
              ),
            TweenAnimationBuilder(
              key: ValueKey((date, done)),
              tween: Tween(begin: still ? 1.0 : 0.0, end: 1.0),
              duration: Duration(milliseconds: still ? 0 : 240 + 12 * delay),
              curve: Interval(
                delay * 12 / (240 + 12 * delay),
                1,
                curve: done ? Curves.easeOutBack : Curves.easeOut,
              ),
              builder: (context, v, child) =>
                  Transform.scale(scale: v, child: child),
              child: Container(
                width: _size,
                height: _size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? colors.primary : null,
                  border: date == today && !done
                      ? Border.all(color: colors.onSurface, width: 1.5)
                      : null,
                ),
                child: Text(
                  '${date.day}',
                  textScaler: TextScaler.noScaling,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: done
                        ? colors.onPrimary
                        : date.isAfter(today)
                        ? colors.onSurfaceVariant
                        : colors.onSurface,
                    fontWeight: done ? FontWeight.w600 : null,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
