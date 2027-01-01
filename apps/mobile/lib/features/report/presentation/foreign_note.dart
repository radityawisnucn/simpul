import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';

/// What a report says about foreign currency journals (BR-35): the ones left
/// out for lack of any rate, with how many when the server counted them, and
/// that some used the nearest stored rate. Nothing when neither applies.
class ForeignNote extends StatelessWidget {
  const ForeignNote({
    super.key,
    this.excluded = false,
    this.count = 0,
    this.approximated = false,
  });

  final bool excluded;
  final int count;
  final bool approximated;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        if (excluded)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              count > 0
                  ? l10n.reportForeignExcludedCount(count)
                  : l10n.reportForeignExcluded,
              textAlign: TextAlign.center,
            ),
          ),
        if (approximated)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(l10n.fxFlowApproximated, textAlign: TextAlign.center),
          ),
      ],
    );
  }
}
