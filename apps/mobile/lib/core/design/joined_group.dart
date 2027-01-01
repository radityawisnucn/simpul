import 'package:flutter/material.dart';

import 'motion.dart';
import 'notched_card.dart';
import 'smooth_change.dart';

/// A summary that opens (ADR-0042): a card with a tab at its bottom edge that
/// fills the cut in the top of the next one, so a column of them locks
/// together. The chevron sits in the tab. Open, [child] lies under it. The card
/// looks the same open or closed (ADR-0046).
class JoinedGroup extends StatelessWidget {
  const JoinedGroup({
    super.key,
    required this.id,
    required this.icon,
    required this.label,
    required this.corner,
    required this.amount,
    required this.open,
    required this.onToggle,
    required this.child,
    this.first = false,
    this.amountId,
    this.pill,
    this.note,
  });

  /// Semantics identifier of the card.
  final String id;
  final IconData icon;
  final String label;

  /// Top right: how many.
  final String corner;

  /// Null while it is not known, or when there is none.
  final String? amount;
  final String? amountId;

  /// A share or a count, and what it is of.
  final String? pill;
  final String? note;
  final bool open;
  final VoidCallback onToggle;
  final Widget child;

  /// Nothing above it to lock into: a flat top.
  final bool first;

  /// How deep the cut is, and the tab that fills it.
  static const cut = 16.0;

  /// How much of the width the cut takes.
  static const share = 0.24;
  static const _gap = 5.0;

  @override
  Widget build(BuildContext context) {
    final time = Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 320,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _card(context, time),
        AnimatedSize(
          duration: time,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: open
              ? Padding(
                  // Clear of the tab.
                  padding: const EdgeInsets.only(top: cut + 10, bottom: 22),
                  child: child,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  Widget _card(BuildContext context, Duration time) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final ink = colors.onSurface;
    final soft = colors.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(bottom: _gap),
      child: PressScale(
        child: CustomPaint(
          painter: _GroupShape(colors.surface, first ? 0 : cut),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              MergeSemantics(
                child: Semantics(
                  identifier: id,
                  button: true,
                  expanded: open,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(28),
                      // Ink would light up the box and not the tab below it, as
                      // if the two were apart. Keyboard focus still shows.
                      splashFactory: NoSplash.splashFactory,
                      highlightColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      onTap: onToggle,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          first ? 18 : 22,
                          18,
                          14,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 18,
                          children: [
                            Row(
                              spacing: 10,
                              children: [
                                CircleAvatar(
                                  radius: 15,
                                  backgroundColor: colors.primary,
                                  child: Icon(
                                    icon,
                                    size: 17,
                                    color: colors.onPrimary,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    label,
                                    style: text.titleMedium!.copyWith(
                                      color: ink,
                                    ),
                                  ),
                                ),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 130,
                                  ),
                                  child: Text(
                                    corner,
                                    textAlign: TextAlign.end,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.bodyMedium!.copyWith(
                                      color: ink,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              spacing: 12,
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    spacing: 4,
                                    children: [
                                      if (pill != null) _Pill(pill!),
                                      if (note != null)
                                        Text(
                                          note!,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: text.bodySmall!.copyWith(
                                            color: soft,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                if (amount != null)
                                  Expanded(
                                    flex: 6,
                                    child: Semantics(
                                      identifier: amountId,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerRight,
                                        child: AmountText(
                                          amount!,
                                          smooth: true,
                                          alignment: Alignment.centerRight,
                                          style: text.headlineMedium!.copyWith(
                                            color: ink,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: -cut + 1,
                child: IgnorePointer(
                  child: AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: time,
                    child: Icon(Icons.expand_more, size: 22, color: soft),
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

class _GroupShape extends CustomPainter {
  const _GroupShape(this.color, this.top);

  final Color color;
  final double top;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    joinedPath(size, top: top, tab: JoinedGroup.cut),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_GroupShape old) => old.color != color || old.top != top;
}

/// The outline of a joined card: cut by [top] above, with a tab of [tab] below
/// the box that is a little narrower than the cut it fills, so the gap between
/// two cards is the same all round.
Path joinedPath(Size size, {required double top, required double tab}) =>
    notchedPath(
      size,
      top: top,
      bottom: -tab,
      share: JoinedGroup.share,
      bottomShare: JoinedGroup.share - 2 * JoinedGroup._gap / size.width,
    );

class _Pill extends StatelessWidget {
  const _Pill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: Theme.of(context).colorScheme.secondaryContainer,
      shape: const StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelMedium,
      ),
    ),
  );
}

/// An amount whose currency sign is smaller than the figure and steps back
/// behind it.
class AmountText extends StatelessWidget {
  const AmountText(
    this.amount, {
    super.key,
    required this.style,
    this.smooth = false,
    this.alignment = AlignmentDirectional.centerStart,
  });

  final String amount;
  final TextStyle style;

  /// Changes with a [SmoothChange]; [alignment] is where it stands on its line.
  final bool smooth;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final at = amount.indexOf(RegExp(r'[\d•]'));
    // A minus is part of the figure, not of the sign.
    final from = at > 0 && RegExp('[-−]').hasMatch(amount[0]) ? 1 : 0;
    final text = Text.rich(
      TextSpan(
        children: [
          if (from > 0) TextSpan(text: amount.substring(0, from)),
          if (at > 0)
            TextSpan(
              text: amount.substring(from, at),
              style: TextStyle(
                fontSize: (style.fontSize ?? 16) * 0.58,
                color: style.color!.withValues(alpha: 0.6),
              ),
            ),
          TextSpan(text: at > 0 ? amount.substring(at) : amount),
        ],
      ),
      style: style,
    );
    return smooth
        ? SmoothChange(amount, alignment: alignment, child: text)
        : text;
  }
}
