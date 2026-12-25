import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/color_stack.dart';
import '../../../core/design/rolling_text.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../allocate/domain/allocation.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/journal.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../setup/domain/money.dart';
import '../domain/slide_amount.dart';
import '../domain/target_progress.dart';

const _icons = {
  'darurat|emergency|jaga': Icons.umbrella_outlined,
  'libur|trip|travel|jalan|holiday|umrah|haji': Icons.flight_takeoff,
  'rumah|house|home|kpr|kontrak': Icons.cottage_outlined,
  'mobil|car': Icons.directions_car_outlined,
  'motor|sepeda|bike': Icons.two_wheeler,
  'laptop|komputer|mac|pc': Icons.laptop_mac,
  'hp|phone|ponsel': Icons.smartphone,
  'nikah|kawin|wedding': Icons.favorite_border,
  'sekolah|kuliah|kursus|school|course': Icons.school_outlined,
  'kado|hadiah|gift': Icons.card_giftcard,
};

IconData targetIcon(String name) {
  final words = name.toLowerCase().split(RegExp(r'\W+'));
  for (final MapEntry(:key, :value) in _icons.entries) {
    if (key.split('|').any((k) => words.any((w) => w.startsWith(k)))) {
      return value;
    }
  }
  return Icons.savings_outlined;
}

/// The savings goals as bands of colour: one is open, a tap on another opens
/// it and closes the first (ADR-0028).
class TargetStack extends StatefulWidget {
  const TargetStack({super.key, required this.targets});

  final List<Envelope> targets;

  @override
  State<TargetStack> createState() => _TargetStackState();
}

class _TargetStackState extends State<TargetStack> {
  late String? _open = widget.targets.firstOrNull?.key;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, t) in widget.targets.indexed)
            _Band(
              key: ValueKey(t.key),
              target: t,
              color: stackFill(i),
              open: t.key == _open,
              onToggle: () =>
                  setState(() => _open = _open == t.key ? null : t.key),
            ),
          Semantics(
            identifier: SemanticsIds.budgetsNewTargetButton,
            button: true,
            child: Material(
              color: theme.colorScheme.secondaryContainer,
              child: InkWell(
                onTap: () => context.push('/targets/new'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 18,
                  ),
                  child: Row(
                    spacing: 12,
                    children: [
                      const Icon(Icons.add, size: 22),
                      Expanded(
                        child: Text(
                          l10n.budgetsNewTarget,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A little past the end and back, once.
const _spring = Cubic(0.3, 1.25, 0.5, 1);

class _Band extends ConsumerStatefulWidget {
  const _Band({
    super.key,
    required this.target,
    required this.color,
    required this.open,
    required this.onToggle,
  });

  final Envelope target;
  final Color color;
  final bool open;
  final VoidCallback onToggle;

  @override
  ConsumerState<_Band> createState() => _BandState();
}

class _BandState extends ConsumerState<_Band> with JournalAttempt {
  static const _small = 36.0;
  static const _large = 108.0;

  var _stop = 0;

  /// Where the money comes from: the account with the most Free Funds.
  // shortcut: one source, the richest; the Budget's detail and Allocate take
  // money from any other. Add a picker here when that is asked for.
  Account? _source() {
    final view = ref.watch(moneyViewProvider);
    return accountsOf(view)
        .where((a) => a.budgeted && a.currency == view.currency)
        .fold<Account?>(
          null,
          (best, a) =>
              best == null || a.freeFundsMinor > best.freeFundsMinor ? a : best,
        );
  }

  Future<void> _save(Account from, int amount, bool server) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final view = ref.read(moneyViewProvider);
    final t = widget.target;
    if (server) {
      final account = from.pocket ?? from.walletId;
      final lines = [BudgetShare(budgetId: t.key, amountMinor: amount)];
      final done = await post(
        (account, t.key, amount),
        null,
        (repo, key, at) => repo.allocate(
          accountId: account,
          lines: lines,
          idempotencyKey: key,
          occurredAt: at,
        ),
      );
      if (done == null) return;
    } else {
      ref
          .read(journalProvider.notifier)
          .add(
            Entry(
              from: (
                walletId: from.walletId,
                pocket: from.pocket,
                budget: null,
              ),
              to: (walletId: from.walletId, pocket: from.pocket, budget: t.key),
              amountMinor: amount,
              title: l10n.transferTitle(l10n.freeFunds, t.name),
              detail: l10n.transferNotSpent,
            ),
          );
    }
    HapticFeedback.mediumImpact();
    if (mounted) setState(() => _stop = 0);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          l10n.targetAdded(
            formatMoney(amount, view.currency, l10n.localeName),
            t.name,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final currency = ref.watch(moneyViewProvider.select((v) => v.currency));
    final server = serverMode;
    final t = widget.target;
    final open = widget.open;
    String money(int minor) => formatMoney(minor, currency, l10n.localeName);

    const ink = Palet.putih;
    final soft = ink.withValues(alpha: 0.82);
    final still = MediaQuery.disableAnimationsOf(context);
    final time = still ? Duration.zero : const Duration(milliseconds: 420);
    final fade = still ? Duration.zero : const Duration(milliseconds: 220);

    final from = _source();
    final left = t.limitMinor - t.remainingMinor;
    final reached = targetReached(t.remainingMinor, t.limitMinor);
    final room = math.min(left, from?.freeFundsMinor ?? 0);
    final adding = slideAmount(room, _stop);
    final request = (from?.pocket ?? from?.walletId, t.key, adding);

    return AnimatedContainer(
      duration: fade,
      color: widget.color,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MergeSemantics(
                child: Semantics(
                  identifier: '${SemanticsIds.budgetsItem}.${t.key}',
                  button: true,
                  expanded: open,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: widget.onToggle,
                      child: AnimatedPadding(
                        duration: time,
                        curve: Curves.easeOutCubic,
                        padding: EdgeInsetsDirectional.fromSTEB(
                          open ? 20 : 18 + _small + 12,
                          18,
                          open ? _large + 28 : 18,
                          open ? 4 : 18,
                        ),
                        child: Row(
                          spacing: 12,
                          children: [
                            Expanded(
                              child: AnimatedDefaultTextStyle(
                                duration: time,
                                curve: Curves.easeOutCubic,
                                style:
                                    (open ? text.titleLarge : text.titleMedium)!
                                        .copyWith(color: ink),
                                child: Text(t.name),
                              ),
                            ),
                            if (!open)
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 140,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    money(t.remainingMinor),
                                    style: text.titleMedium!.copyWith(
                                      color: ink,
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
              AnimatedSize(
                duration: time,
                curve: _spring,
                alignment: Alignment.topCenter,
                child: !open
                    ? const SizedBox(width: double.infinity)
                    : TweenAnimationBuilder(
                        tween: Tween(begin: still ? 1.0 : 0.0, end: 1.0),
                        duration: time,
                        curve: const Interval(0.25, 1, curve: Curves.easeOut),
                        builder: (context, o, child) =>
                            Opacity(opacity: o, child: child),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ConstrainedBox(
                                // The badge hangs beside these lines.
                                constraints: const BoxConstraints(
                                  minHeight: 76,
                                ),
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    end: _large + 8,
                                  ),
                                  child: Text(
                                    [
                                      if (reached)
                                        l10n.targetReached
                                      else if (t.limitMinor > 0)
                                        l10n.targetToGo(money(left - adding)),
                                      if (t.targetDate != null)
                                        l10n.targetDueOn(
                                          DateFormat.yMMM(
                                            l10n.localeName,
                                          ).format(t.targetDate!),
                                        ),
                                    ].join('\n'),
                                    style: text.bodyMedium!.copyWith(
                                      color: soft,
                                    ),
                                  ),
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Row(
                                  spacing: 8,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    RollingText(
                                      money(t.remainingMinor + adding),
                                      style: text.displaySmall!.copyWith(
                                        color: ink,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (t.limitMinor > 0)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 6,
                                        ),
                                        child: Text(
                                          l10n.targetOf(money(t.limitMinor)),
                                          style: text.bodyMedium!.copyWith(
                                            color: soft,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (left > 0 && room > 0)
                                _Slide(
                                  color: widget.color,
                                  label: l10n.targetSlideLabel(t.name),
                                  valueAt: (stop) =>
                                      money(slideAmount(room, stop)),
                                  stop: _stop,
                                  onChanged: sending
                                      ? null
                                      : (s) => setState(() => _stop = s),
                                )
                              else if (left > 0)
                                Text(
                                  l10n.targetNoFunds,
                                  style: text.bodyMedium!.copyWith(color: soft),
                                ),
                              if (failureText(
                                    request,
                                    fundsText: l10n.allocateErrorFunds,
                                  )
                                  case final failure?)
                                Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Semantics(
                                    identifier: SemanticsIds.targetAddErrorText,
                                    child: DefaultTextStyle.merge(
                                      style: const TextStyle(color: ink),
                                      child: failure,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Row(
                                spacing: 8,
                                children: [
                                  Expanded(
                                    child: AnimatedSwitcher(
                                      duration: fade,
                                      layoutBuilder: (current, previous) =>
                                          Stack(
                                            alignment: AlignmentDirectional
                                                .centerStart,
                                            children: [...previous, ?current],
                                          ),
                                      child: adding > 0 && from != null
                                          ? Semantics(
                                              key: const ValueKey('save'),
                                              identifier:
                                                  SemanticsIds.targetAddButton,
                                              child: FilledButton(
                                                style: FilledButton.styleFrom(
                                                  backgroundColor: ink,
                                                  foregroundColor: Palet.tinta,
                                                ),
                                                onPressed: sending
                                                    ? null
                                                    : () => _save(
                                                        from,
                                                        adding,
                                                        server,
                                                      ),
                                                child: Text(
                                                  l10n.targetSaveAmount(
                                                    money(adding),
                                                  ),
                                                ),
                                              ),
                                            )
                                          : Text(
                                              left > 0 && room > 0
                                                  ? l10n.targetFrom(from!.label)
                                                  : '',
                                              style: text.bodySmall!.copyWith(
                                                color: soft,
                                              ),
                                            ),
                                    ),
                                  ),
                                  Semantics(
                                    identifier: SemanticsIds.targetDetailButton,
                                    child: TextButton(
                                      style: TextButton.styleFrom(
                                        foregroundColor: ink,
                                      ),
                                      onPressed: () => context.go(
                                        '/goals/${Uri.encodeComponent(t.key)}',
                                      ),
                                      child: Text(l10n.targetOpen),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
          // One badge for both states: it flies from the strip to the corner.
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: AnimatedPadding(
                  duration: time,
                  curve: Curves.easeOutCubic,
                  padding: EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: open ? 14 : 10,
                  ),
                  child: AnimatedAlign(
                    duration: time,
                    curve: Curves.easeOutCubic,
                    alignment: open
                        ? AlignmentDirectional.topEnd
                        : AlignmentDirectional.centerStart,
                    child: TweenAnimationBuilder(
                      tween: Tween<double>(end: open ? _large : _small),
                      duration: time,
                      curve: _spring,
                      builder: (context, size, _) => CustomPaint(
                        painter: _Scallop(ink.withValues(alpha: 0.18)),
                        child: SizedBox.square(
                          dimension: size,
                          child: Icon(
                            targetIcon(t.name),
                            size: size * 0.52,
                            color: ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A disc with a wavy edge, like a bottle cap.
class _Scallop extends CustomPainter {
  const _Scallop(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const waves = 12;
    const points = 144;
    final c = size.center(Offset.zero);
    final path = Path();
    for (var i = 0; i < points; i++) {
      final a = i / points * 2 * math.pi;
      final r = size.width / 2 * (0.94 + 0.06 * math.cos(a * waves));
      final p = c + Offset.fromDirection(a, r);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Scallop old) => old.color != color;
}

/// The track with the coin. Dragging picks the amount; nothing is saved
/// until the button under it is pressed.
class _Slide extends StatelessWidget {
  const _Slide({
    required this.color,
    required this.label,
    required this.valueAt,
    required this.stop,
    required this.onChanged,
  });

  final Color color;
  final String label;
  final String Function(int stop) valueAt;
  final int stop;
  final ValueChanged<int>? onChanged;

  static const _height = 56.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final change = onChanged;
    void set(int to) {
      final next = to.clamp(0, slideStops);
      if (next == stop) return;
      HapticFeedback.selectionClick();
      change!(next);
    }

    return Semantics(
      identifier: SemanticsIds.targetSlider,
      slider: true,
      label: label,
      value: valueAt(stop),
      increasedValue: valueAt(math.min(stop + 1, slideStops)),
      decreasedValue: valueAt(math.max(stop - 1, 0)),
      onIncrease: change == null ? null : () => set(stop + 1),
      onDecrease: change == null ? null : () => set(stop - 1),
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: change != null,
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowRight): _Step(1),
          SingleActivator(LogicalKeyboardKey.arrowUp): _Step(1),
          SingleActivator(LogicalKeyboardKey.arrowLeft): _Step(-1),
          SingleActivator(LogicalKeyboardKey.arrowDown): _Step(-1),
        },
        actions: {
          _Step: CallbackAction<_Step>(onInvoke: (i) => set(stop + i.by)),
        },
        child: Builder(
          builder: (context) => LayoutBuilder(
            builder: (context, box) {
              final travel = box.maxWidth - _height;
              final x = travel * stop / slideStops;
              void at(double dx) =>
                  set(((dx - _height / 2) / travel * slideStops).round());
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragStart: change == null
                    ? null
                    : (d) => at(d.localPosition.dx),
                onHorizontalDragUpdate: change == null
                    ? null
                    : (d) => at(d.localPosition.dx),
                onTapUp: change == null ? null : (d) => at(d.localPosition.dx),
                child: Container(
                  height: _height,
                  decoration: BoxDecoration(
                    color: Palet.tinta.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(_height / 2),
                    border: Focus.of(context).hasFocus
                        ? Border.all(color: Palet.putih, width: 2)
                        : null,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedOpacity(
                        opacity: stop == 0 ? 1 : 0,
                        duration: const Duration(milliseconds: 160),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: _height,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              l10n.targetSlide,
                              style: Theme.of(context).textTheme.titleMedium!
                                  .copyWith(color: Palet.putih),
                            ),
                          ),
                        ),
                      ),
                      AnimatedPositioned(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 90),
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: x + _height,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Palet.putih.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(_height / 2),
                          ),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: const EdgeInsets.all(5),
                              child: _Coin(color: color, turn: x / 46),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Step extends Intent {
  const _Step(this.by);

  final int by;
}

/// Rolls along with the finger.
class _Coin extends StatelessWidget {
  const _Coin({required this.color, required this.turn});

  final Color color;
  final double turn;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: Transform.rotate(
      angle: turn,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Palet.putih,
          shape: BoxShape.circle,
        ),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2),
            ),
            child: Icon(Icons.add, size: 20, color: color),
          ),
        ),
      ),
    ),
  );
}
