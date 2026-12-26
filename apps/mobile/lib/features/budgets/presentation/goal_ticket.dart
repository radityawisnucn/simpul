import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/design/notched_card.dart';
import '../../../core/design/rolling_text.dart';
import '../../../core/design/tokens.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/envelopes.dart';
import '../../setup/domain/money.dart';
import '../domain/goal_parts.dart';
import '../domain/target_progress.dart';
import 'target_saver.dart';

const _partIcons = {
  'tiket|ticket|pesawat|flight|kereta|train': Icons.airplane_ticket_outlined,
  'hotel|penginapan|lodging|villa|kos|sewa': Icons.hotel_outlined,
  'makan|food|jajan|katering|kuliner': Icons.restaurant,
  'transport|bensin|mobil|taksi|taxi|car|ojek': Icons.directions_car_outlined,
  'oleh|souvenir|kado|gift': Icons.card_giftcard,
};

IconData partIcon(String name) {
  final words = name.toLowerCase().split(RegExp(r'\W+'));
  for (final MapEntry(:key, :value) in _partIcons.entries) {
    if (key.split('|').any(words.contains)) return value;
  }
  return Icons.sell_outlined;
}

/// A goal as a ticket (ADR-0041): when it is due, its name and mark, what is
/// saved, and a stub whose bars are its progress. As tall as it is told to
/// be, or as its content with [picture].
class GoalTicket extends StatelessWidget {
  const GoalTicket({
    super.key,
    required this.target,
    required this.color,
    required this.currency,
    this.adding = 0,
    this.amounts = true,
    this.picture = false,
    this.opens = false,
  });

  final Envelope target;
  final Color color;
  final String currency;

  /// Picked on the slider, counted in.
  final int adding;

  /// Off, the ticket shows no figure but its percent.
  final bool amounts;

  /// To be shared: the parts are on the ticket itself.
  final bool picture;

  /// A tap opens the goal: the arrow says so.
  final bool opens;

  static double stubHeight(BuildContext context) =>
      64 * math.max(1, MediaQuery.textScalerOf(context).scale(1));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final t = target;
    const ink = Palet.putih;
    final soft = ink.withValues(alpha: 0.82);
    final saved = t.remainingMinor + adding;
    final covered = t.coveredMinor + adding;
    final percent = targetProgressPercent(covered, t.limitMinor);
    final stub = stubHeight(context);
    String money(int minor) => formatMoney(minor, currency, l10n.localeName);

    final art = Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Transform.rotate(
          angle: -0.1,
          child: TargetBadge(t.name, size: 148),
        ),
      ),
    );
    return ClipPath(
      clipper: _TicketClipper(stub),
      child: ColoredBox(
        color: color,
        child: Column(
          mainAxisSize: picture ? MainAxisSize.min : MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _maybeExpanded(
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 12),
                child: Column(
                  mainAxisSize: picture ? MainAxisSize.min : MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 24),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              t.targetDate == null
                                  ? ''
                                  : DateFormat.yMMMM(
                                      l10n.localeName,
                                    ).format(t.targetDate!),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.labelLarge!.copyWith(color: ink),
                            ),
                          ),
                          if (opens)
                            const Icon(
                              Icons.arrow_outward,
                              size: 22,
                              color: ink,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t.name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.headlineMedium!.copyWith(
                        color: ink,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _maybeExpanded(art),
                    const SizedBox(height: 8),
                    if (amounts) ...[
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: RollingText(
                          money(covered),
                          style: text.headlineSmall!.copyWith(
                            color: ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (t.limitMinor > 0)
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            l10n.targetOf(money(t.limitMinor)),
                            style: text.bodyMedium!.copyWith(color: soft),
                          ),
                        ),
                    ],
                    if (picture && t.parts.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      for (final (i, has) in fillParts(saved, t.parts).indexed)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            spacing: 10,
                            children: [
                              Icon(
                                t.parts[i].paid
                                    ? Icons.check_circle
                                    : partIcon(t.parts[i].name),
                                size: 18,
                                color: ink,
                              ),
                              Expanded(
                                child: Text(
                                  t.parts[i].name,
                                  style: text.bodyLarge!.copyWith(color: ink),
                                ),
                              ),
                              Text(
                                amounts
                                    ? money(t.parts[i].amountMinor)
                                    : '${targetProgressPercent(has, t.parts[i].amountMinor)}%',
                                style: text.titleSmall!.copyWith(color: ink),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: CustomPaint(
                size: const Size(double.infinity, 0),
                painter: DashedPainter(ink.withValues(alpha: 0.5)),
              ),
            ),
            SizedBox(
              height: stub,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  spacing: 6,
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          t.parts.isEmpty ? '' : l10n.goalParts(t.parts.length),
                          style: text.titleSmall!.copyWith(color: ink),
                        ),
                      ),
                    ),
                    Semantics(
                      label: l10n.budgetProgress(percent),
                      child: TweenAnimationBuilder(
                        tween: Tween<double>(end: percent / 100),
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                        builder: (context, v, _) => CustomPaint(
                          size: const Size(76, 30),
                          painter: _Bars(v),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ExcludeSemantics(
                        child: Text(
                          '$percent%',
                          textAlign: TextAlign.end,
                          style: text.titleSmall!.copyWith(color: ink),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _maybeExpanded(Widget child) =>
      picture ? child : Expanded(child: child);
}

/// Round corners, and a bite out of each side where the stub tears off.
class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper(this.stub);

  final double stub;

  @override
  Path getClip(Size size) {
    final y = size.height - stub;
    return Path.combine(
      PathOperation.difference,
      Path()..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(32)),
      ),
      Path()
        ..addOval(Rect.fromCircle(center: Offset(0, y), radius: 11))
        ..addOval(Rect.fromCircle(center: Offset(size.width, y), radius: 11)),
    );
  }

  @override
  bool shouldReclip(_TicketClipper old) => old.stub != stub;
}

/// The code on the stub: as many of its bars are lit as the goal is far.
class _Bars extends CustomPainter {
  const _Bars(this.share);

  final double share;

  static const _widths = [2, 1, 3, 1, 2, 3, 1, 1, 3, 2, 1, 3, 1, 2, 1, 3, 2, 1];

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 1.4;
    final total = _widths.fold(0.0, (a, w) => a + w + gap) - gap;
    final unit = size.width / total;
    final paint = Paint();
    var x = 0.0;
    for (final (i, w) in _widths.indexed) {
      final lit = share > 0 && i < (share * _widths.length).ceil();
      paint.color = Palet.putih.withValues(alpha: lit ? 1 : 0.32);
      canvas.drawRect(Rect.fromLTWH(x, 0, w * unit, size.height), paint);
      x += (w + gap) * unit;
    }
  }

  @override
  bool shouldRepaint(_Bars old) => old.share != share;
}
