import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../wealth/domain/asset.dart' show FxStamp;
import '../../wealth/presentation/wealth_widgets.dart' show rateText;

/// The rate behind a converted total (FR-FX-04), and a word in text when it
/// is old (FR-FX-03). [style] carries the colour the surface needs.
class RateCaption extends StatelessWidget {
  const RateCaption({
    super.key,
    required this.fx,
    required this.rateId,
    required this.staleId,
    required this.style,
    this.align = TextAlign.center,
  });

  final FxStamp fx;
  final String rateId;
  final String staleId;
  final TextStyle style;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = DateFormat.MMMd(l10n.localeName).format(fx.rateDate);
    return Column(
      crossAxisAlignment: align == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Semantics(
          identifier: rateId,
          child: Text(
            l10n.fxReference(date, rateText(fx.rate, l10n.localeName)),
            textAlign: align,
            style: style,
          ),
        ),
        if (fx.stale)
          Semantics(
            identifier: staleId,
            liveRegion: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Icon(Icons.warning_amber_rounded, size: 16, color: style.color),
                Flexible(
                  child: Text(
                    l10n.fxStale(date),
                    textAlign: align,
                    style: style,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
