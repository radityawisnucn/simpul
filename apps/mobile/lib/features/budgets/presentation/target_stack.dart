import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/motion.dart';
import '../../../core/design/color_stack.dart';
import '../../../core/design/rolling_text.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../domain/goal_parts.dart';
import 'target_saver.dart';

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
              child: PressScale(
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
          ),
        ],
      ),
    );
  }
}

/// A little past the end and back, once.
const _spring = Cubic(0.3, 1.25, 0.5, 1);

class _Band extends ConsumerWidget {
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

  static const _small = 36.0;
  static const _large = 108.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final currency = ref.watch(moneyViewProvider.select((v) => v.currency));
    final t = target;
    String money(int minor) => formatMoney(minor, currency, l10n.localeName);

    const ink = Palet.putih;
    final soft = ink.withValues(alpha: 0.82);
    final still = MediaQuery.disableAnimationsOf(context);
    final time = still ? Duration.zero : const Duration(milliseconds: 420);
    final fade = still ? Duration.zero : const Duration(milliseconds: 220);

    return TargetSaver(
      target: t,
      color: color,
      builder: (context, adding, controls) => AnimatedContainer(
        duration: fade,
        color: color,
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
                      child: PressScale(
                        child: InkWell(
                          onTap: onToggle,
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
                                        (open
                                                ? text.titleLarge
                                                : text.titleMedium)!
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
                                        money(t.coveredMinor),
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
                                      targetNote(l10n, t, adding, currency),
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
                                        money(t.coveredMinor + adding),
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
                                controls,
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
                        builder: (context, size, _) =>
                            TargetBadge(t.name, size: size),
                      ),
                    ),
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
