import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/presentation/wallet_card.dart';

/// Every drawing is laid out on this canvas and scaled down to fit.
const introArtSize = Size(328, 340);

/// 0 before [from], 1 after [to] on the drawing's 0..1 clock, eased by [curve].
double _span(
  Animation<double> t,
  double from,
  double to, [
  Curve curve = Curves.linear,
]) => curve.transform(((t.value - from) / (to - from)).clamp(0.0, 1.0));

Institution _skin(String code) =>
    institutions.firstWhere((i) => i.code == code);

/// Fades in while moving [rise] down and [slide] in from the side.
class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.t,
    required this.from,
    required this.to,
    this.rise = 12,
    this.slide = 0,
    required this.child,
  });

  final Animation<double> t;
  final double from;
  final double to;
  final double rise;
  final double slide;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final v = _span(t, from, to, Curves.easeOutCubic);
    return Opacity(
      opacity: v,
      child: Transform.translate(
        offset: Offset((1 - v) * -slide, (1 - v) * rise),
        child: child,
      ),
    );
  }
}

/// The drawing is an illustration: its words do not follow the text scale.
TextStyle _label(BuildContext context, {Color? color, bool bold = false}) =>
    Theme.of(context).textTheme.labelLarge!.copyWith(
      fontSize: 14,
      color: color,
      fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
    );

Widget _text(BuildContext context, String text, TextStyle style) =>
    Text(text, style: style, textScaler: TextScaler.noScaling);

BoxDecoration _panel(BuildContext context, double radius) {
  final colors = Theme.of(context).colorScheme;
  return BoxDecoration(
    color: colors.surface,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: colors.outlineVariant),
  );
}

class _Tick extends StatelessWidget {
  const _Tick({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Transform.scale(
      scale: scale,
      child: CircleAvatar(
        radius: 14,
        backgroundColor: colors.primary,
        child: Icon(Icons.check, size: 16, color: colors.onPrimary),
      ),
    );
  }
}

/// Slide 1: three Wallet cards fan out, two example chips float in.
class IntroCardsArt extends StatelessWidget {
  const IntroCardsArt({super.key, required this.t});

  final Animation<double> t;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget card(
      String code,
      double left,
      double top,
      double angle,
      double from,
    ) {
      final v = _span(t, from, from + 0.5, Curves.easeOutCubic);
      return Positioned(
        left: left,
        top: top,
        width: 232,
        // Fades in fast: two cards half faded on top of each other look muddy.
        child: Opacity(
          opacity: (v * 3).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - v) * 64),
            child: Transform.rotate(
              angle: angle * v,
              child: WalletCard(
                skin: _skin(code),
                title: _skin(code).name,
                minHeight: 146,
              ),
            ),
          ),
        ),
      );
    }

    Widget chip(String label, String detail, double from) => _Reveal(
      t: t,
      from: from,
      to: from + 0.25,
      child: DecoratedBox(
        decoration: _panel(context, 22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              _text(context, label, _label(context, bold: true)),
              _text(
                context,
                detail,
                _label(
                  context,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return AnimatedBuilder(
      animation: t,
      builder: (context, _) => SizedBox.fromSize(
        size: introArtSize,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            card('bca', 8, 84, -0.157, 0),
            card('jago', 88, 60, 0.122, 0.09),
            card('gopay', 44, 128, 0, 0.18),
            Positioned(
              left: 0,
              top: 0,
              child: chip(l10n.introChipBill, l10n.introChipBillDue, 0.55),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: chip(l10n.introChipLunch, l10n.introChipLunchAmount, 0.65),
            ),
          ],
        ),
      ),
    );
  }
}

/// Slide 2: the Wallet balance split into Budget bars; the rest is Dana Bebas.
class IntroBudgetsArt extends StatelessWidget {
  const IntroBudgetsArt({super.key, required this.t});

  final Animation<double> t;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    // Each bar is that Budget's share of the Wallet balance.
    final rows = [
      (l10n.introBudgetFood, 0.35, colors.onSurfaceVariant),
      (l10n.introBudgetTransport, 0.20, colors.onSurfaceVariant),
      (l10n.introBudgetBills, 0.15, colors.onSurfaceVariant),
      (l10n.freeFunds, 0.30, colors.primary),
    ];

    return AnimatedBuilder(
      animation: t,
      builder: (context, _) => SizedBox.fromSize(
        size: introArtSize,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Reveal(
                t: t,
                from: 0,
                to: 0.25,
                child: DecoratedBox(
                  decoration: _panel(context, 16),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: _text(
                      context,
                      l10n.knotWallet,
                      _label(context, bold: true).copyWith(fontSize: 16),
                    ),
                  ),
                ),
              ),
              for (final (i, (label, share, color)) in rows.indexed) ...[
                SizedBox(height: i == 3 ? 36 : 24),
                _Reveal(
                  t: t,
                  from: 0.15 + 0.1 * i,
                  to: 0.4 + 0.1 * i,
                  child: _text(context, label, _label(context, bold: true)),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: ColoredBox(
                    color: colors.outlineVariant,
                    child: SizedBox(
                      height: 14,
                      child: FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor:
                            share *
                            _span(
                              t,
                              0.3 + 0.12 * i,
                              0.7 + 0.12 * i,
                              Curves.easeOutCubic,
                            ),
                        child: ColoredBox(color: color),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Slide 3: amount, Budget and Wallet filled in one after another.
class IntroRecordArt extends StatelessWidget {
  const IntroRecordArt({super.key, required this.t});

  final Animation<double> t;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final steps = [
      (l10n.introStepAmount, l10n.introStepAmountValue),
      (l10n.introStepWallet, _skin('bca').name),
      (l10n.introStepBudget, l10n.introBudgetFood),
    ];

    return AnimatedBuilder(
      animation: t,
      builder: (context, _) => SizedBox.fromSize(
        size: introArtSize,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 16,
          children: [
            for (final (i, (label, value)) in steps.indexed)
              _Reveal(
                t: t,
                from: i * 0.26,
                to: i * 0.26 + 0.2,
                child: DecoratedBox(
                  decoration: _panel(context, 16),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      spacing: 14,
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: colors.secondaryContainer,
                          child: _text(
                            context,
                            '${i + 1}',
                            _label(context, bold: true),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _text(
                                context,
                                label,
                                _label(
                                  context,
                                  color: colors.onSurfaceVariant,
                                ).copyWith(fontSize: 13),
                              ),
                              SizedBox(
                                height: 28,
                                child: _text(
                                  context,
                                  value.substring(
                                    0,
                                    (value.length *
                                            _span(
                                              t,
                                              i * 0.26 + 0.08,
                                              i * 0.26 + 0.3,
                                            ))
                                        .floor(),
                                  ),
                                  _label(
                                    context,
                                    bold: true,
                                  ).copyWith(fontSize: 18),
                                ),
                              ),
                            ],
                          ),
                        ),
                        _Tick(
                          scale: _span(
                            t,
                            i * 0.26 + 0.28,
                            i * 0.26 + 0.38,
                            Curves.easeOutBack,
                          ),
                        ),
                      ],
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

/// Slide 4: three facts tick in, one by one.
class IntroBankArt extends StatelessWidget {
  const IntroBankArt({super.key, required this.t});

  final Animation<double> t;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final facts = [
      l10n.introFactNoBank,
      l10n.introFactNoMoney,
      l10n.introFactDelete,
    ];

    return AnimatedBuilder(
      animation: t,
      builder: (context, _) => SizedBox.fromSize(
        size: introArtSize,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 16,
          children: [
            for (final (i, fact) in facts.indexed)
              _Reveal(
                t: t,
                from: i * 0.25,
                to: i * 0.25 + 0.25,
                rise: 0,
                slide: 16,
                child: DecoratedBox(
                  decoration: _panel(context, 16),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      spacing: 14,
                      children: [
                        _Tick(
                          scale: _span(
                            t,
                            i * 0.25 + 0.15,
                            i * 0.25 + 0.3,
                            Curves.easeOutBack,
                          ),
                        ),
                        Expanded(
                          child: _text(
                            context,
                            fact,
                            _label(context, bold: true).copyWith(fontSize: 15),
                          ),
                        ),
                      ],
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
