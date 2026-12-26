import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../../report/domain/category_report.dart';

/// A softly tinted card that opens the page behind its figure.
class OverviewTile extends StatelessWidget {
  const OverviewTile({
    super.key,
    required this.id,
    required this.title,
    required this.onTap,
    this.tint,
    this.trailing,
    this.children = const [],
  });

  final String id;
  final String title;
  final VoidCallback onTap;
  final Color? tint;
  final String? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    return MergeSemantics(
      child: Semantics(
        identifier: id,
        button: true,
        child: Material(
          color: tint == null
              ? surface
              : Color.alphaBlend(tint!.withValues(alpha: 0.1), surface),
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    children: [
                      Text(title, style: theme.textTheme.titleSmall),
                      if (trailing != null)
                        Text(trailing!, style: theme.textTheme.bodySmall),
                    ],
                  ),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The figure of a tile; long amounts shrink instead of wrapping.
class TileFigure extends StatelessWidget {
  const TileFigure(this.value, {super.key, this.note});

  final String value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(value, style: theme.textTheme.headlineSmall),
        ),
        if (note != null)
          Text(
            note!,
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// [child] drawn twice: over the first [part] of the width in the inverse
/// colours, so the text stays readable where the fill runs behind it.
class FilledPart extends StatelessWidget {
  const FilledPart({super.key, required this.part, required this.child});

  final double part;
  final Widget Function(Color ink) child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final still = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: still ? part : 0, end: part),
      duration: Duration(milliseconds: still ? 0 : 700),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Stack(
        children: [
          child(colors.onSurface),
          Positioned.fill(
            child: ExcludeSemantics(
              child: ClipRect(
                clipper: _Part(v, Directionality.of(context)),
                child: ColoredBox(
                  color: colors.onSurface,
                  child: child(colors.surface),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Part extends CustomClipper<Rect> {
  const _Part(this.part, this.direction);

  final double part;
  final TextDirection direction;

  @override
  Rect getClip(Size size) {
    final w = size.width * part;
    return direction == TextDirection.ltr
        ? Rect.fromLTWH(0, 0, w, size.height)
        : Rect.fromLTWH(size.width - w, 0, w, size.height);
  }

  @override
  bool shouldReclip(_Part old) =>
      old.part != part || old.direction != direction;
}

/// This month's running total over last month's, on one scale.
class TrendArea extends StatelessWidget {
  const TrendArea({
    super.key,
    required this.now,
    required this.before,
    required this.nowLabel,
    required this.beforeLabel,
    required this.color,
  });

  /// Running totals from the 1st.
  final List<int> now;
  final List<int> before;
  final String nowLabel;
  final String beforeLabel;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: TweenAnimationBuilder(
        tween: Tween<double>(begin: still ? 1 : 0, end: 1),
        duration: Duration(milliseconds: still ? 0 : 900),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => CustomPaint(
          size: const Size(double.infinity, 112),
          painter: _TrendPainter(
            now: now,
            before: before,
            nowLabel: nowLabel,
            beforeLabel: beforeLabel,
            color: color,
            ink: theme.colorScheme.onSurface,
            style: theme.textTheme.labelSmall!,
            shown: v,
          ),
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter({
    required this.now,
    required this.before,
    required this.nowLabel,
    required this.beforeLabel,
    required this.color,
    required this.ink,
    required this.style,
    required this.shown,
  });

  final List<int> now;
  final List<int> before;
  final String nowLabel;
  final String beforeLabel;
  final Color color;
  final Color ink;
  final TextStyle style;

  /// 0..1: how much of the width has been drawn.
  final double shown;

  static const _top = 18.0;

  @override
  void paint(Canvas canvas, Size size) {
    final days = math.max(math.max(now.length, before.length), 2);
    final peak = [...now, ...before].fold(0, math.max);
    if (peak == 0) return;
    final base = size.height;
    Offset at(List<int> v, int i) => Offset(
      size.width * i / (days - 1),
      // A refund can take the total below zero: it rests on the base line.
      base - (base - _top) * math.max(v[i], 0) / peak,
    );
    Path line(List<int> v) {
      final p = Path()..moveTo(at(v, 0).dx, at(v, 0).dy);
      for (var i = 1; i < v.length; i++) {
        p.lineTo(at(v, i).dx, at(v, i).dy);
      }
      return p;
    }

    Path area(List<int> v) => line(v)
      ..lineTo(at(v, v.length - 1).dx, base)
      ..lineTo(0, base)
      ..close();

    canvas
      ..save()
      ..clipRect(Offset.zero & Size(size.width * shown, size.height));
    if (before.length > 1) {
      canvas.drawPath(
        area(before),
        Paint()..color = color.withValues(alpha: 0.22),
      );
      final stroke = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      for (final m in line(before).computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 7) {
          canvas.drawPath(m.extractPath(d, d + 4), stroke);
        }
      }
    }
    if (now.length > 1) canvas.drawPath(area(now), Paint()..color = color);
    canvas.restore();

    if (shown < 1) return;
    void label(String text, Offset end) {
      final p = TextPainter(
        text: TextSpan(
          text: text,
          style: style.copyWith(color: ink),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      p
        ..paint(
          canvas,
          Offset(
            (end.dx - p.width).clamp(0, size.width - p.width),
            math.max(end.dy - p.height - 3, 0),
          ),
        )
        ..dispose();
    }

    if (now.isNotEmpty) label(nowLabel, at(now, now.length - 1));
    // Both ends in the same place: the first label says enough.
    if (before.length > 1 && before.length - now.length > 4) {
      label(beforeLabel, at(before, before.length - 1));
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.shown != shown ||
      old.now != now ||
      old.before != before ||
      old.color != color ||
      old.ink != ink;
}

/// The parts as areas: the largest on the left, the others stacked beside it.
class PartsMap extends StatelessWidget {
  const PartsMap({
    super.key,
    required this.slices,
    required this.name,
    required this.color,
  });

  final List<Slice> slices;
  final String Function(Slice) name;
  final Color Function(int) color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall!;
    final total = slices.fold(0, (sum, s) => sum + s.minor);
    int flex(int minor) => math.max((minor / total * 1000).round(), 1);
    Widget box(int i) {
      final fill = color(i);
      // Whichever reads better on this fill.
      final light = (1.05) / (fill.computeLuminance() + 0.05);
      return Container(
        color: fill,
        padding: const EdgeInsets.all(6),
        alignment: AlignmentDirectional.topStart,
        // A box too small for one whole word shows its color alone.
        child: LayoutBuilder(
          builder: (context, box) {
            final text = TextPainter(
              text: TextSpan(
                text: name(slices[i]),
                style: style.copyWith(
                  color: light >= 4.5 ? Palet.putih : Palet.tinta,
                ),
              ),
              textDirection: Directionality.of(context),
              textScaler: TextScaler.noScaling,
              maxLines: 2,
              ellipsis: '…',
            )..layout(maxWidth: box.maxWidth);
            final fits =
                text.height <= box.maxHeight &&
                text.minIntrinsicWidth <= box.maxWidth;
            final span = text.text!;
            text.dispose();
            return fits
                ? RichText(
                    text: span,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  )
                : const SizedBox.shrink();
          },
        ),
      );
    }

    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 104,
          child: Row(
            spacing: 2,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: flex(slices.first.minor), child: box(0)),
              if (slices.length > 1)
                Expanded(
                  flex: math.max(1000 - flex(slices.first.minor), 1),
                  child: Column(
                    spacing: 2,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 1; i < slices.length; i++)
                        Expanded(flex: flex(slices[i].minor), child: box(i)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A labelled bar against the largest of its group.
class FlowBar extends StatelessWidget {
  const FlowBar({
    super.key,
    required this.label,
    required this.part,
    required this.color,
  });

  final String label;
  final double part;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: part.clamp(0, 1),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            color: color,
            backgroundColor: color.withValues(alpha: 0.18),
          ),
        ),
      ],
    ),
  );
}
