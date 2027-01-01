import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/appear.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/setup_path.dart';

/// One setup screen, one question: a centred title and one dark button
/// (ADR-0032). [step], which one of how many, is only read out, not drawn.
class SetupStep extends StatelessWidget {
  const SetupStep({
    super.key,
    required this.title,
    required this.children,
    required this.actions,
    this.step,
    this.subtitle,
    this.backId,
    this.onBack,
    this.trailing,
  });

  final (int, int)? step;
  final String title;
  final String? subtitle;
  final String? backId;
  final VoidCallback? onBack;
  final Widget? trailing;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SimpulPage(
      centered: true,
      title: title,
      titleHint: step == null ? null : l10n.setupStep(step!.$1, step!.$2),
      subtitle: subtitle,
      backId: backId,
      onBack: onBack,
      trailing: trailing,
      actions: actions,
      children: [
        for (final (i, child) in children.indexed)
          Appear(key: child.key, index: i, child: child),
      ],
    );
  }
}

/// The next question fades in over the last, a little from the side.
/// Going back it comes from the other one.
Page<void> setupPage(GoRouterState state, Widget child) {
  final at = _order.indexOf(state.uri.path);
  if (at != _at) _back = at < _at;
  _at = at;
  final from = _back ? -0.08 : 0.08;
  return CustomTransitionPage(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 380),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, _, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      // The old page is gone before the new words are readable.
      final t = CurvedAnimation(
        parent: animation,
        curve: const Interval(0.25, 1, curve: Curves.easeOutCubic),
      );
      return ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor.withValues(
          alpha: (animation.value * 4).clamp(0, 1),
        ),
        child: FadeTransition(
          opacity: t,
          child: SlideTransition(
            position: Tween(
              begin: Offset(from, 0),
              end: Offset.zero,
            ).animate(t),
            child: child,
          ),
        ),
      );
    },
    child: child,
  );
}

/// The steps in their order, and the last one shown.
final _order = [
  for (final (path, _) in setupSteps) path,
  '/setup/keep',
  '/setup/done',
];
var _at = -1;
var _back = false;

/// Goes on without the step.
class SetupSkip extends StatelessWidget {
  const SetupSkip({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: SemanticsIds.setupSkipButton,
    child: TextButton(
      onPressed: onPressed,
      child: Text(AppLocalizations.of(context).setupSkip),
    ),
  );
}

/// A large answer. Picking it turns it dark and opens its [child] inside.
class SetupChoice extends StatelessWidget {
  const SetupChoice({
    super.key,
    required this.id,
    required this.title,
    required this.selected,
    required this.onTap,
    this.hint,
    this.child,
  });

  final String id;
  final String title;
  final String? hint;
  final bool selected;
  final VoidCallback onTap;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final still = MediaQuery.disableAnimationsOf(context);
    final time = Duration(milliseconds: still ? 0 : 320);
    final ink = selected ? colors.surface : colors.onSurface;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedContainer(
        duration: time,
        curve: Curves.easeOutCubic,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: selected ? colors.onSurface : colors.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                container: true,
                identifier: id,
                inMutuallyExclusiveGroup: true,
                checked: selected,
                child: InkWell(
                  onTap: onTap,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 64),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedDefaultTextStyle(
                            duration: time,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium!.copyWith(
                              color: ink,
                            ),
                            child: Text(title),
                          ),
                          if (hint != null)
                            AnimatedDefaultTextStyle(
                              duration: time,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall!.copyWith(
                                color: selected
                                    ? colors.surface.withValues(alpha: 0.75)
                                    : colors.onSurfaceVariant,
                              ),
                              child: Text(hint!),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedSize(
                duration: time,
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: selected && child != null
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                        child: child,
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round numbers or weekdays inside a dark [SetupChoice].
class SetupDots extends StatelessWidget {
  const SetupDots({
    super.key,
    required this.idPrefix,
    required this.labels,
    required this.selected,
    required this.onSelected,
    this.spoken,
  });

  final String idPrefix;

  /// The first one is 1.
  final List<String> labels;

  /// What is read out instead of [labels].
  final List<String>? spoken;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final (i, label) in labels.indexed)
          Semantics(
            identifier: '$idPrefix.${i + 1}',
            selected: i + 1 == selected,
            child: TextButton(
              style: TextButton.styleFrom(
                backgroundColor: i + 1 == selected ? colors.surface : null,
                foregroundColor: i + 1 == selected
                    ? colors.onSurface
                    : colors.surface,
                minimumSize: Size.zero,
                padding: EdgeInsets.zero,
                shape: const CircleBorder(),
                textStyle: theme.textTheme.labelLarge,
              ),
              onPressed: () => onSelected(i + 1),
              child: Padding(
                padding: const EdgeInsets.all(4),
                // Large text shrinks instead of being cut off.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, semanticsLabel: spoken?[i]),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
