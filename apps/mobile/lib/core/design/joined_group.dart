import 'package:flutter/material.dart';

import 'notched_card.dart';
import 'tokens.dart';

/// A summary that opens (ADR-0039): a dark card with a step cut into the
/// middle of its top and bottom edge. Under another one the two cuts are one
/// hole, where the chevron of the upper card sits. Open, the dark colour goes
/// and [child] lies under it.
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
    this.amountId,
    this.pill,
    this.note,
  });

  /// Semantics identifier of the card.
  final String id;
  final IconData icon;
  final String label;

  /// Top right: how many, which card, what span.
  final String corner;

  /// Null while it is not known.
  final String? amount;
  final String? amountId;

  /// A share or a count, and what it is of.
  final String? pill;
  final String? note;
  final bool open;
  final VoidCallback onToggle;
  final Widget child;

  static const _cut = 13.0;
  static const _gap = 5.0;
  static const _knob = 26.0;

  @override
  Widget build(BuildContext context) {
    final time = Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 320,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TweenAnimationBuilder(
          tween: Tween(end: open ? 1.0 : 0.0),
          duration: time,
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => _card(context, v, time),
        ),
        AnimatedSize(
          duration: time,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: open
              ? Padding(
                  padding: const EdgeInsets.only(top: 14, bottom: 22),
                  child: child,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  /// [v] is 0 closed, 1 open.
  Widget _card(BuildContext context, double v, Duration time) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final fill = Color.lerp(Palet.amethyst900, colors.surface, v)!;
    final ink = Color.lerp(Palet.putih, colors.onSurface, v)!;
    final soft = Color.lerp(
      Palet.putih.withValues(alpha: 0.72),
      colors.onSurfaceVariant,
      v,
    )!;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: _gap),
          child: NotchedCard(
            color: fill,
            top: 9,
            bottom: _cut,
            share: 0.2,
            child: MergeSemantics(
              child: Semantics(
                identifier: id,
                button: true,
                expanded: open,
                child: InkWell(
                  onTap: onToggle,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 18, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 18,
                      children: [
                        Row(
                          spacing: 10,
                          children: [
                            CircleAvatar(
                              radius: 15,
                              backgroundColor: Palet.amethyst200,
                              child: Icon(icon, size: 17, color: Palet.tinta),
                            ),
                            Expanded(
                              child: Text(
                                label,
                                style: text.titleMedium!.copyWith(color: ink),
                              ),
                            ),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 150),
                              child: Text(
                                corner,
                                textAlign: TextAlign.end,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodyMedium!.copyWith(color: ink),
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
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                            Expanded(
                              flex: 6,
                              child: Semantics(
                                identifier: amountId,
                                child: amount == null
                                    ? const SizedBox.shrink()
                                    : FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerRight,
                                        child: AmountText(
                                          amount!,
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
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: _gap + _cut - _knob - 1,
          child: Center(
            child: GestureDetector(
              excludeFromSemantics: true,
              onTap: onToggle,
              child: Container(
                width: _knob * 1.7,
                height: _knob,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: Palet.amethyst200,
                  shape: const StadiumBorder(),
                ),
                child: AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: time,
                  child: const Icon(
                    Icons.expand_more,
                    size: 20,
                    color: Palet.tinta,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const ShapeDecoration(
      color: Palet.amethyst200,
      shape: StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(
          context,
        ).textTheme.labelMedium!.copyWith(color: Palet.tinta),
      ),
    ),
  );
}

/// An amount whose currency sign steps back behind the figure.
class AmountText extends StatelessWidget {
  const AmountText(this.amount, {super.key, required this.style});

  final String amount;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final at = amount.indexOf(RegExp(r'\d'));
    // A minus is part of the figure, not of the sign.
    final from = at > 0 && RegExp('[-−]').hasMatch(amount[0]) ? 1 : 0;
    return Text.rich(
      TextSpan(
        children: [
          if (from > 0) TextSpan(text: amount.substring(0, from)),
          if (at > 0)
            TextSpan(
              text: amount.substring(from, at),
              style: TextStyle(color: style.color!.withValues(alpha: 0.45)),
            ),
          TextSpan(text: at > 0 ? amount.substring(at) : amount),
        ],
      ),
      style: style,
    );
  }
}
