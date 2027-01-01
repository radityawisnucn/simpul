import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import 'knot_art.dart';
import 'motion.dart';

/// A page, or the main part of it, that could not be loaded: the thread is
/// torn, why, and one way on (ADR-0083).
class FailedView extends StatelessWidget {
  const FailedView({
    super.key,
    required this.text,
    required this.retryId,
    required this.onRetry,
    this.textId,
  });

  final String text;
  final String? textId;
  final String retryId;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Center(
              child: CustomPaint(
                size: const Size(112, 84),
                painter: _Torn(colors.primary, colors.onSurfaceVariant),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _Words(title: l10n.failedTitle, body: text, bodyId: textId),
          const SizedBox(height: 20),
          Semantics(
            container: true,
            identifier: retryId,
            child: PressScale(
              child: FilledButton(
                onPressed: onRetry,
                child: Text(l10n.moneyRetry),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A part of a page that failed while the rest is there: one line.
class FailedLine extends StatelessWidget {
  const FailedLine({
    super.key,
    required this.text,
    required this.retryId,
    required this.onRetry,
    this.textId,
    this.ink,
  });

  final String text;
  final String? textId;
  final String retryId;
  final VoidCallback? onRetry;

  /// The colour of words, on a ground that is not the theme's.
  final Color? ink;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final words = Semantics(
      identifier: textId,
      container: true,
      liveRegion: true,
      child: Text(
        text,
        style: theme.textTheme.bodySmall!.copyWith(
          color: ink ?? theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
    final again = Semantics(
      identifier: retryId,
      container: true,
      child: PressScale(
        child: TextButton(
          style: TextButton.styleFrom(
            foregroundColor: ink,
            textStyle: theme.textTheme.titleSmall,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          onPressed: onRetry,
          child: Text(AppLocalizations.of(context).moneyRetry),
        ),
      ),
    );
    // Beside large words there is no room for the button.
    return MediaQuery.textScalerOf(context).scale(10) > 13
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [words, again],
          )
        : Row(
            spacing: 8,
            children: [
              Expanded(child: words),
              again,
            ],
          );
  }
}

/// Nothing here yet, or nothing that fits: the shape of what will be, faded,
/// why it is empty, and the way on.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.title,
    required this.body,
    this.id,
    this.example = true,
    this.actions = const [],
  });

  final String title;
  final String body;
  final String? id;

  /// The faded rows; without them where there is little room.
  final bool example;
  final List<({String id, String label, VoidCallback onTap})> actions;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (example) ...[
          const ExcludeSemantics(
            child: Column(
              spacing: 8,
              children: [
                Opacity(opacity: 0.7, child: _Ghost(0.5)),
                Opacity(opacity: 0.35, child: _Ghost(0.4)),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
        Semantics(
          container: true,
          identifier: id,
          child: _Words(title: title, body: body),
        ),
        if (actions.isNotEmpty) const SizedBox(height: 20),
        for (final (i, a) in actions.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          Semantics(
            container: true,
            identifier: a.id,
            child: PressScale(
              child: FilledButton(
                style: i == 0
                    ? null
                    : FilledButton.styleFrom(
                        backgroundColor: colors.surface,
                        foregroundColor: colors.onSurface,
                      ),
                onPressed: a.onTap,
                child: Text(a.label, textAlign: TextAlign.center),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Words extends StatelessWidget {
  const _Words({required this.title, required this.body, this.bodyId});

  final String title;
  final String body;
  final String? bodyId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      spacing: 6,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        Semantics(
          identifier: bodyId,
          liveRegion: bodyId != null,
          child: Text(
            body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// A row that is not there: a mark, two lines, an amount.
class _Ghost extends StatelessWidget {
  const _Ghost(this.name);

  /// How much of the row the name takes.
  final double name;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Widget bar(double height, {double? width}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(height < 20 ? height / 2 : 12),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        spacing: 12,
        children: [
          bar(36, width: 36),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                FractionallySizedBox(widthFactor: name, child: bar(10)),
                FractionallySizedBox(widthFactor: name * 0.6, child: bar(8)),
              ],
            ),
          ),
          bar(10, width: 64),
        ],
      ),
    );
  }
}

/// The knot with its thread torn in two.
class _Torn extends CustomPainter {
  const _Torn(this.ink, this.loose);

  final Color ink;
  final Color loose;

  @override
  void paint(Canvas canvas, Size size) {
    final knot = KnotPaths.round.computeMetrics().first;
    final bounds = KnotPaths.round.getBounds();
    final scale = size.height / (bounds.height + 8);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-bounds.center.dx, -bounds.center.dy);
    final long = knot.length;
    canvas
      ..save()
      ..translate(-9, 0)
      ..drawPath(knot.extractPath(0, long * 0.44), line..color = ink)
      ..restore()
      ..translate(9, 3)
      ..drawPath(
        knot.extractPath(long * 0.52, long * 0.95),
        line..color = loose,
      );
  }

  @override
  bool shouldRepaint(_Torn old) => old.ink != ink || old.loose != loose;
}
