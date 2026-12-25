import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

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

/// Under a goal's name: what is still to go, with [adding] counted in, and by
/// when.
String targetNote(
  AppLocalizations l10n,
  Envelope t,
  int adding,
  String currency,
) => [
  if (targetReached(t.remainingMinor, t.limitMinor))
    l10n.targetReached
  else if (t.limitMinor > 0)
    l10n.targetToGo(
      formatMoney(
        t.limitMinor - t.remainingMinor - adding,
        currency,
        l10n.localeName,
      ),
    ),
  if (t.targetDate != null)
    l10n.targetDueOn(DateFormat.yMMM(l10n.localeName).format(t.targetDate!)),
].join('\n');

/// Saves into one goal from any of the goal views: it holds the amount picked
/// on the slider and sends it. [builder] places the controls and shows the
/// amount with what is being added.
class TargetSaver extends ConsumerStatefulWidget {
  const TargetSaver({
    super.key,
    required this.target,
    required this.color,
    required this.builder,
    this.onFill = true,
    this.compact = false,
  });

  final Envelope target;
  final Color color;

  /// The controls lie on a card of [color] itself, not on the page.
  final bool onFill;

  /// Narrow: the save button takes the place of the details link.
  final bool compact;
  final Widget Function(BuildContext context, int adding, Widget controls)
  builder;

  @override
  ConsumerState<TargetSaver> createState() => _TargetSaverState();
}

class _TargetSaverState extends ConsumerState<TargetSaver> with JournalAttempt {
  var _stop = 0;

  @override
  void didUpdateWidget(TargetSaver old) {
    super.didUpdateWidget(old);
    if (old.target.key != widget.target.key) _stop = 0;
  }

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
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final currency = ref.watch(moneyViewProvider.select((v) => v.currency));
    final server = serverMode;
    final t = widget.target;
    String money(int minor) => formatMoney(minor, currency, l10n.localeName);

    final ink = widget.onFill ? Palet.putih : theme.colorScheme.onSurface;
    final soft = widget.onFill
        ? ink.withValues(alpha: 0.82)
        : theme.colorScheme.onSurfaceVariant;
    final from = _source();
    final left = t.limitMinor - t.remainingMinor;
    final room = math.min(left, from?.freeFundsMinor ?? 0);
    final adding = slideAmount(room, _stop);
    final request = (from?.pocket ?? from?.walletId, t.key, adding);

    final save = adding > 0 && from != null
        ? Semantics(
            key: const ValueKey('save'),
            container: true,
            identifier: SemanticsIds.targetAddButton,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: ink,
                foregroundColor: widget.onFill
                    ? Palet.tinta
                    : theme.colorScheme.surface,
              ),
              onPressed: sending ? null : () => _save(from, adding, server),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.targetSaveAmount(money(adding))),
              ),
            ),
          )
        : null;
    final details = Semantics(
      container: true,
      identifier: SemanticsIds.targetDetailButton,
      child: TextButton(
        style: TextButton.styleFrom(foregroundColor: ink),
        onPressed: () => context.go('/goals/${Uri.encodeComponent(t.key)}'),
        child: Text(l10n.targetOpen),
      ),
    );
    Widget swap(Widget child) => AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [...previous, ?current],
      ),
      child: child,
    );

    final controls = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (left > 0 && room > 0)
          _Slide(
            color: widget.color,
            onFill: widget.onFill,
            label: l10n.targetSlideLabel(t.name),
            valueAt: (stop) => money(slideAmount(room, stop)),
            stop: _stop,
            onChanged: sending ? null : (s) => setState(() => _stop = s),
          )
        else if (left > 0)
          Text(
            l10n.targetNoFunds,
            style: text.bodyMedium!.copyWith(color: soft),
          ),
        if (failureText(request, fundsText: l10n.allocateErrorFunds)
            case final failure?)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              identifier: SemanticsIds.targetAddErrorText,
              child: DefaultTextStyle.merge(
                style: TextStyle(color: ink),
                child: failure,
              ),
            ),
          ),
        const SizedBox(height: 8),
        if (widget.compact)
          swap(SizedBox(width: double.infinity, child: save ?? details))
        else
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: swap(
                  save ??
                      Text(
                        left > 0 && room > 0
                            ? l10n.targetFrom(from!.label)
                            : '',
                        style: text.bodySmall!.copyWith(color: soft),
                      ),
                ),
              ),
              details,
            ],
          ),
      ],
    );
    return widget.builder(context, adding, controls);
  }
}

/// The mark of a goal on a wavy disc.
class TargetBadge extends StatelessWidget {
  const TargetBadge(this.name, {super.key, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      painter: _Scallop(Palet.putih.withValues(alpha: 0.18)),
      child: SizedBox.square(
        dimension: size,
        child: Icon(targetIcon(name), size: size * 0.52, color: Palet.putih),
      ),
    ),
  );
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
    required this.onFill,
    required this.label,
    required this.valueAt,
    required this.stop,
    required this.onChanged,
  });

  final Color color;

  /// Lies on a card of [color] itself, not on the page.
  final bool onFill;
  final String label;
  final String Function(int stop) valueAt;
  final int stop;
  final ValueChanged<int>? onChanged;

  static const _height = 56.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final change = onChanged;
    final ink = onFill ? Palet.putih : Theme.of(context).colorScheme.onSurface;
    void set(int to) {
      final next = to.clamp(0, slideStops);
      if (next == stop) return;
      HapticFeedback.selectionClick();
      change!(next);
    }

    return Semantics(
      container: true,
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
                    color: onFill
                        ? Palet.tinta.withValues(alpha: 0.28)
                        : color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(_height / 2),
                    border: Focus.of(context).hasFocus
                        ? Border.all(color: ink, width: 2)
                        : null,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedOpacity(
                        opacity: stop == 0 ? 1 : 0,
                        duration: const Duration(milliseconds: 160),
                        child: Padding(
                          // Clear of the coin.
                          padding: const EdgeInsetsDirectional.only(
                            start: _height + 4,
                            end: 12,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              l10n.targetSlide,
                              style: Theme.of(
                                context,
                              ).textTheme.titleMedium!.copyWith(color: ink),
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
                            color: onFill
                                ? Palet.putih.withValues(alpha: 0.28)
                                : color,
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
