import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';

/// Foreign currency journals a report left out (BR-35), with how many when
/// the server counted them.
class ForeignNote extends StatelessWidget {
  const ForeignNote({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        count > 0
            ? l10n.reportForeignExcludedCount(count)
            : l10n.reportForeignExcluded,
        textAlign: TextAlign.center,
      ),
    );
  }
}
