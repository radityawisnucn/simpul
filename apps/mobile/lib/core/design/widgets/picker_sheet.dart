import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../semantics_ids.dart';
import '../simpul_theme.dart';
import '../tokens.g.dart';
import 'monogram.dart';

class PickerItem<T> {
  const PickerItem({
    required this.value,
    required this.title,
    required this.subtitle,
    required this.color,
  });
  final T value;
  final String title;

  /// Usually the balance, so the user chooses with context (spec 12.2).
  final String subtitle;
  final Color color;
}

class PickerGroup<T> {
  const PickerGroup(this.label, this.items);
  final String label;
  final List<PickerItem<T>> items;
}

/// Bottom sheet picker for Rekening or Amplop. Returns null on Batal.
Future<T?> showPickerSheet<T>(
  BuildContext context, {
  required String title,
  required List<PickerGroup<T>> groups,
}) {
  // The sheet lives on the root navigator; keep the caller's language
  // (a Localizations.override above the caller would otherwise be lost).
  final locale = Localizations.localeOf(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (outer) => Localizations.override(
      context: outer,
      locale: locale,
      child: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          final t = Theme.of(context).extension<SimpulColors>()!.tokens;
          var index = 0;
          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SimpulSpace.s8,
                    ),
                    child: Row(
                      children: [
                        Semantics(
                          identifier: SemanticsIds.pickerCancelButton,
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(l10n.pickerCancel),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: SimpulType.headline.copyWith(
                              color: t.textPrimary,
                            ),
                          ),
                        ),
                        // Balances the Batal button so the title stays centered.
                        const SizedBox(width: 64),
                      ],
                    ),
                  ),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final g in groups) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              SimpulSpace.s20,
                              SimpulSpace.s16,
                              SimpulSpace.s20,
                              SimpulSpace.s4,
                            ),
                            child: Text(
                              g.label,
                              style: SimpulType.footnote.copyWith(
                                color: t.textSecondary,
                              ),
                            ),
                          ),
                          for (final item in g.items)
                            Semantics(
                              identifier: SemanticsIds.pickerItem(index++),
                              child: ListTile(
                                minTileHeight: 56,
                                leading: Monogram(
                                  label: item.title,
                                  color: item.color,
                                ),
                                title: Text(
                                  item.title,
                                  style: SimpulType.headline.copyWith(
                                    color: t.textPrimary,
                                  ),
                                ),
                                subtitle: Text(
                                  item.subtitle,
                                  style: SimpulType.subhead.copyWith(
                                    color: t.textSecondary,
                                  ),
                                ),
                                onTap: () => Navigator.pop(context, item.value),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}
