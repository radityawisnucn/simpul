import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/loading.dart';
import '../../../core/design/quiet_tap.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../core/sound.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../report/presentation/trend_card.dart' show Month;
import '../domain/streak.dart';
import 'flame.dart';
import 'streak_art.dart';
import 'share_streak_sheet.dart';
import 'streak_provider.dart';
import 'streak_seen.dart';

/// Days in a row with something recorded (ADR-0060). It opens as tall as the
/// count and the week; pulled up it fills the screen with the month and the
/// milestones.
class StreakSheet extends ConsumerStatefulWidget {
  const StreakSheet({super.key});

  @override
  ConsumerState<StreakSheet> createState() => _StreakSheetState();
}

enum _Step { waiting, lit, done }

class _StreakSheetState extends ConsumerState<StreakSheet>
    with TickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  late final _heat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final _fire = FireClock(vsync: this);
  late final _rise = AnimationController(vsync: this);
  final _pull = DraggableScrollableController();
  ScrollController? _scroll;

  /// What the small size shows, and how tall that is.
  final _first = GlobalKey();
  var _firstHeight = 340.0;

  /// The small size, as a part of the screen.
  var _small = 0.5;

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

  /// The small size follows what is in it: the button to record, large text.
  void _measure() {
    if (!mounted) return;
    final height = _first.currentContext?.size?.height;
    if (height == null || (height - _firstHeight).abs() < 1) return;
    final wasSmall = _pull.isAttached && (_pull.size - _small).abs() < 0.01;
    setState(() => _firstHeight = height);
    // Once it has moved, the sheet keeps its size whatever the new one is.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && wasSmall && _pull.isAttached) _pull.jumpTo(_small);
    });
  }

  void _toggle(double small) {
    final to = _pull.size > (1 + small) / 2 ? small : 1.0;
    // The small size shows the first part, wherever the full one was read.
    if (to == small) _scroll?.jumpTo(0);
    _still
        ? _pull.jumpTo(to)
        : _pull.animateTo(
            to,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
          );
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
    _pull.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final foot = MediaQuery.paddingOf(context).bottom;

    return LayoutBuilder(
      builder: (context, box) {
        final small = _small =
            ((_Head.height + _firstHeight + foot) / box.maxHeight).clamp(
              0.3,
              0.95,
            );
        return DraggableScrollableSheet(
          controller: _pull,
          expand: false,
          initialChildSize: small,
          minChildSize: small / 2,
          maxChildSize: 1,
          snap: true,
          snapSizes: [small],
          builder: (context, scroll) => ScrollConfiguration(
            behavior: ScrollConfiguration.of(
              context,
            ).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
            child: CustomScrollView(
              controller: _scroll = scroll,
              slivers: [
                // Inside the scroll view, so that it pulls the sheet as well.
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _Head(
                    pull: _pull,
                    small: small,
                    ground: Theme.of(context).scaffoldBackgroundColor,
                    onToggle: () => _toggle(small),
                    onShare: streak == null || streak.current == 0
                        ? null
                        : () => showShareStreakSheet(context, streak),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    key: _first,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: _firstPart(async),
                  ),
                ),
                // Small, nothing of the month shows under the week.
                SliverToBoxAdapter(
                  child: ListenableBuilder(
                    listenable: _pull,
                    builder: (context, _) => SizedBox(
                      height: _pull.isAttached
                          ? foot * ((1 - _pull.size) / (1 - small)).clamp(0, 1)
                          : foot,
                    ),
                  ),
                ),
                if (streak != null)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 24 + foot),
                    sliver: SliverList.list(
                      children: [
                        _MonthCard(
                          today: streak.today,
                          month: _month,
                          latest: _month0,
                          onMonth: (m) => setState(() => _month = m),
                        ),
                        const SizedBox(height: 12),
                        _Milestones(streak: streak),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _firstPart(AsyncValue<Streak> async) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final streak = async.value;
    void retry() => ref.invalidate(streakProvider(_month0));

    if (streak == null) {
      return async.isLoading
          ? Loading(
              onRetry: retry,
              child: const Column(
                spacing: 14,
                children: [
                  Bone(width: 150, height: 88, radius: 24),
                  Bone(width: 140, height: 20),
                  Bone(height: 132, radius: 24),
                ],
              ),
            )
          : _Failed(onRetry: retry);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 12,
          children: [
            _flame(l10n, theme),
            Flexible(
              child: ExcludeSemantics(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedBuilder(
                    animation: _clock,
                    builder: (context, _) => Text(
                      '${(streak.current * span(_clock.value, 0.1, 0.6)).round()}',
                      style: text.displayLarge!.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        Semantics(
          container: true,
          identifier: SemanticsIds.streakCountText,
          label: l10n.streakDays(streak.current),
          excludeSemantics: true,
          child: Text(
            l10n.streakUnit(streak.current),
            textAlign: TextAlign.center,
            style: text.titleLarge,
          ),
        ),
        const SizedBox(height: 4),
        Semantics(
          container: true,
          identifier: _wentUp
              ? SemanticsIds.streakLevelText
              : SemanticsIds.streakLongestText,
          liveRegion: _wentUp,
          child: Text(
            _wentUp
                ? (_now == StreakLevel.spark
                      ? l10n.streakLit
                      : l10n.streakLevelUp)
                : streak.longest == 0
                ? l10n.streakStart
                : l10n.streakBest(streak.longest),
            textAlign: TextAlign.center,
            style: text.bodyMedium!.copyWith(color: colors.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 16),
        _Week(streak: streak, clock: _clock),
        if (!streak.recordedToday) ...[
          const SizedBox(height: 12),
          Semantics(
            identifier: SemanticsIds.streakRecordButton,
            child: FilledButton(
              onPressed: () => context.push('/add'),
              child: Text(l10n.streakRecord),
            ),
          ),
        ],
      ],
    );
  }

  Widget _flame(AppLocalizations l10n, ThemeData theme) {
    final art = CustomPaint(
      size: const Size(72, 88),
      painter: StreakArt.burning(
        _clock,
        from: theme.colorScheme.primary,
        ground: theme.scaffoldBackgroundColor,
        mode: theme.brightness,
        burning: StreakFire(
          heat: _heat,
          fire: _fire,
          rise: _rise,
          was: _was,
          now: _now,
        ),
      ),
    );
    if (_now == null) return art;
    return Semantics(
      identifier: SemanticsIds.streakFlameButton,
      button: true,
      label: l10n.streakStir,
      onTap: _poke,
      child: QuietTap(
        onTap: _poke,
        builder: (context, focused) => Container(
          foregroundDecoration: focused
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.onSurface,
                    width: 2,
                  ),
                )
              : null,
          child: art,
        ),
      ),
    );
  }
}

/// The handle, the button to close and the title; they stay on top.
class _Head extends SliverPersistentHeaderDelegate {
  const _Head({
    required this.pull,
    required this.small,
    required this.ground,
    required this.onToggle,
    required this.onShare,
  });

  final DraggableScrollableController pull;
  final double small;
  final Color ground;
  final VoidCallback onToggle;

  /// Null without a streak: nothing to share.
  final VoidCallback? onShare;

  static const height = 76.0;

  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ColoredBox(
      color: ground,
      child: Stack(
        children: [
          Positioned.fill(
            top: 24,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SheetHeader(
                closeId: SemanticsIds.streakCloseButton,
                onClose: () =>
                    context.canPop() ? context.pop() : context.go('/home'),
                confirmId: onShare == null
                    ? null
                    : SemanticsIds.streakShareButton,
                confirmLabel: l10n.streakShareTitle,
                confirmIcon: Icons.ios_share,
                confirmQuiet: true,
                onConfirm: onShare,
                middle: Text(
                  l10n.streakTitle,
                  maxLines: 1,
                  textScaler: MediaQuery.textScalerOf(
                    context,
                  ).clamp(maxScaleFactor: 1.5),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ListenableBuilder(
              listenable: pull,
              builder: (context, _) {
                final full = pull.isAttached && pull.size > (1 + small) / 2;
                return Semantics(
                  container: true,
                  identifier: SemanticsIds.streakPullButton,
                  button: true,
                  label: full ? l10n.streakLess : l10n.streakMore,
                  child: InkResponse(
                    onTap: onToggle,
                    radius: 28,
                    child: SizedBox(
                      width: 88,
                      height: 44,
                      child: Align(
                        // Drawn where every handle is; the finger gets more.
                        alignment: const Alignment(0, -0.4),
                        child: Container(
                          width: 32,
                          height: 4,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.onSurfaceVariant,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_Head old) =>
      old.small != small ||
      old.ground != ground ||
      (old.onShare == null) != (onShare == null);
}

class _Failed extends StatelessWidget {
  const _Failed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        spacing: 12,
        children: [
          Semantics(
            identifier: SemanticsIds.streakErrorText,
            liveRegion: true,
            child: Text(
              l10n.streakFailed,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          Semantics(
            identifier: SemanticsIds.streakRetryButton,
            child: TextButton(onPressed: onRetry, child: Text(l10n.moneyRetry)),
          ),
        ],
      ),
    );
  }
}

/// A card of the sheet: a title, a figure at the end, and what is in it.
class _Card extends StatelessWidget {
  const _Card({required this.title, this.end, required this.children});

  final String title;
  final Widget? end;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: theme.textTheme.titleMedium),
              ),
              ?end,
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

TextStyle _quiet(BuildContext context) {
  final theme = Theme.of(context);
  return theme.textTheme.bodySmall!.copyWith(
    color: theme.colorScheme.onSurfaceVariant,
  );
}

/// M T W T F S S, over the week and over the month.
class _DayNames extends StatelessWidget {
  const _DayNames();

  @override
  Widget build(BuildContext context) {
    final name = DateFormat('EEEEE', AppLocalizations.of(context).localeName);
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Text(
                  // 2024-01-01 was a Monday.
                  name.format(DateTime(2024, 1, 1 + i)),
                  textAlign: TextAlign.center,
                  textScaler: TextScaler.noScaling,
                  style: _quiet(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Monday to Sunday; each recorded day pops in turn.
class _Week extends StatelessWidget {
  const _Week({required this.streak, required this.clock});

  final Streak streak;
  final Animation<double> clock;

  @override
  Widget build(BuildContext context) {
    final today = streak.today;
    return Semantics(
      identifier: SemanticsIds.streakWeekCard,
      container: true,
      explicitChildNodes: true,
      child: _Card(
        title: AppLocalizations.of(context).streakWeek,
        children: [
          const _DayNames(),
          AnimatedBuilder(
            animation: clock,
            builder: (context, _) => Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: _Day(
                      date: DateTime(
                        today.year,
                        today.month,
                        today.day - today.weekday + 1 + i,
                      ),
                      days: streak.days,
                      today: today,
                      pop: span(
                        clock.value,
                        0.2 + i * 0.05,
                        0.4 + i * 0.05,
                        Curves.easeOutBack,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A date in a circle: filled when something was recorded, ringed today.
class _Day extends StatelessWidget {
  const _Day({
    required this.date,
    required this.days,
    required this.today,
    this.id,
    this.pop = 1,
  });

  final String? id;

  final DateTime date;
  final Set<DateTime> days;
  final DateTime today;

  /// 0..1 of the circle's size.
  final double pop;

  static const _size = 40.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final done = days.contains(date);
    final day = DateFormat.MMMMEEEEd(l10n.localeName).format(date);
    return Semantics(
      container: true,
      identifier: id,
      label: done ? l10n.streakDayDone(day) : l10n.streakDayNone(day),
      excludeSemantics: true,
      child: Center(
        child: Container(
          width: _size,
          height: _size,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: date == today
                ? Border.all(color: colors.primary, width: 2)
                : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (done)
                Positioned.fill(
                  child: Transform.scale(
                    scale: pop,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                ),
              Text(
                '${date.day}',
                textScaler: TextScaler.noScaling,
                softWrap: false,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: done && pop > 0.5
                      ? colors.surface
                      : date.isAfter(today)
                      ? colors.onSurfaceVariant
                      : colors.onSurface,
                  fontWeight: done ? FontWeight.w600 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthCard extends ConsumerWidget {
  const _MonthCard({
    required this.today,
    required this.month,
    required this.latest,
    required this.onMonth,
  });

  final DateTime today;
  final Month month;
  final Month latest;
  final ValueChanged<Month> onMonth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final async = ref.watch(streakProvider(month));
    final days = async.value?.days;
    final first = DateTime(month.$1, month.$2);
    final count = DateTime(month.$1, month.$2 + 1, 0).day;
    final weeks = (first.weekday - 1 + count + 6) ~/ 7;

    void step(int by) {
      final d = DateTime(month.$1, month.$2 + by);
      onMonth((d.year, d.month));
    }

    Widget arrow(String id, IconData icon, String tip, VoidCallback? onTap) =>
        Semantics(
          container: true,
          identifier: id,
          child: IconButton(icon: Icon(icon), tooltip: tip, onPressed: onTap),
        );

    Widget legend(BoxDecoration mark, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Container(width: 12, height: 12, decoration: mark),
        Flexible(child: Text(label, style: _quiet(context))),
      ],
    );

    return _Card(
      title: DateFormat.yMMMM(l10n.localeName).format(first),
      end: days == null
          ? null
          : Semantics(
              container: true,
              identifier: SemanticsIds.streakMonthText,
              child: Text(
                l10n.streakOfMonth(
                  days
                      .where((d) => d.year == month.$1 && d.month == month.$2)
                      .length,
                  month == latest ? today.day : count,
                ),
                style: _quiet(context),
              ),
            ),
      children: [
        if (days != null) ...[
          const _DayNames(),
          for (var w = 0; w < weeks; w++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: switch (w * 7 + i + 2 - first.weekday) {
                        final d when d >= 1 && d <= count => _Day(
                          id: '${SemanticsIds.streakDayItem}.$d',
                          date: DateTime(month.$1, month.$2, d),
                          days: days,
                          today: today,
                        ),
                        _ => const SizedBox(height: _Day._size),
                      },
                    ),
                ],
              ),
            ),
        ] else if (async.hasError && !async.isLoading)
          Semantics(
            identifier: SemanticsIds.streakMonthRetryButton,
            child: TextButton(
              onPressed: () => ref.invalidate(streakProvider(month)),
              child: Text(l10n.moneyRetry),
            ),
          )
        else
          // Days not known are not days without a record.
          Loading(
            key: ValueKey(month),
            onRetry: () => ref.invalidate(streakProvider(month)),
            child: Column(
              spacing: 8,
              children: [
                const SizedBox(height: 16),
                for (var w = 0; w < weeks; w++)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      for (var i = 0; i < 7; i++) const Bone.circle(36),
                    ],
                  ),
              ],
            ),
          ),
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  legend(
                    BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.onSurface,
                    ),
                    l10n.streakLogged,
                  ),
                  legend(
                    BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.primary, width: 2),
                    ),
                    l10n.streakToday,
                  ),
                ],
              ),
            ),
            arrow(
              SemanticsIds.streakPrevButton,
              Icons.chevron_left,
              l10n.reportPrevMonth,
              () => step(-1),
            ),
            arrow(
              SemanticsIds.streakNextButton,
              Icons.chevron_right,
              l10n.reportNextMonth,
              month == latest ? null : () => step(1),
            ),
          ],
        ),
      ],
    );
  }
}

class _Milestones extends StatelessWidget {
  const _Milestones({required this.streak});

  final Streak streak;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final days = streak.current;
    final next = streakMilestones.where((m) => m > days).firstOrNull;
    final last = streakMilestones.where((m) => m <= days).lastOrNull ?? 0;

    Widget tile(int m) {
      final on = streak.reachedOn(m);
      final done = on != null;
      String day(DateFormat f) => f.format(on!);
      final ink = done ? colors.surface : colors.onSurface;
      return Expanded(
        child: Semantics(
          container: true,
          identifier: '${SemanticsIds.streakMilestoneItem}.$m',
          label: done
              ? l10n.streakReachedOn(m, day(DateFormat.yMMMMd(l10n.localeName)))
              : l10n.streakCount(m),
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            decoration: BoxDecoration(
              color: done ? colors.onSurface : colors.secondaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text(
                    '$m',
                    style: theme.textTheme.titleMedium!.copyWith(color: ink),
                  ),
                  Text(
                    done
                        ? day(DateFormat('d MMM yy', l10n.localeName))
                        : l10n.streakDayWord,
                    style: theme.textTheme.bodySmall!.copyWith(color: ink),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return _Card(
      title: l10n.streakMilestones,
      end: next == null
          ? null
          : Semantics(
              container: true,
              identifier: SemanticsIds.streakNextText,
              child: Text(
                l10n.streakTo(next - days, next),
                style: _quiet(context),
              ),
            ),
      children: [
        Row(spacing: 8, children: [for (final m in streakMilestones) tile(m)]),
        if (next != null) ...[
          const SizedBox(height: 16),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: math.max(0, (days - last) / (next - last)),
                minHeight: 6,
                color: colors.primary,
                backgroundColor: colors.secondaryContainer,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
