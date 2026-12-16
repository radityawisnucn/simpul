import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';

/// Progress ring of the five setup steps.
class StepRing extends StatelessWidget {
  const StepRing({super.key, required this.step});

  final int step;

  static const steps = 5;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: AppLocalizations.of(context).setupStep(step),
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: 44,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: step / steps,
                strokeWidth: 3,
                backgroundColor: theme.colorScheme.outlineVariant,
              ),
              Center(
                child: Text(
                  '$step/$steps',
                  textScaler: TextScaler.noScaling,
                  style: theme.textTheme.labelMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
