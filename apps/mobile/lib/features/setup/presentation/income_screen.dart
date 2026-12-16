import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/choice_row.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/setup_draft.dart';
import 'setup_controller.dart';
import 'step_ring.dart';

/// O02: base currency and payday (FR-ONB-02, 03).
class IncomeScreen extends ConsumerWidget {
  const IncomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final draft = ref.watch(setupControllerProvider);
    final apply = ref.read(setupControllerProvider.notifier).apply;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(title, style: muted),
          child,
        ],
      ),
    );

    return SimpulPage(
      title: l10n.setupIncomeTitle,
      trailing: const StepRing(step: 1),
      actions: [
        Semantics(
          identifier: SemanticsIds.setupNextButton,
          child: FilledButton(
            // A two-week cycle means nothing without a date (FR-ONB-03).
            onPressed:
                draft.frequency == Frequency.biweekly &&
                    draft.biweeklyDate == null
                ? null
                : () => context.go('/setup/wallets'),
            child: Text(l10n.next),
          ),
        ),
        // Not in the mockup: without it a signed-in user cannot leave setup.
        Semantics(
          identifier: SemanticsIds.setupLogoutButton,
          child: TextButton(
            onPressed: () =>
                ref.read(sessionControllerProvider.notifier).logout(),
            child: Text(l10n.logout),
          ),
        ),
      ],
      children: [
        section(
          l10n.setupCurrency,
          ChoiceRow(
            idPrefix: SemanticsIds.setupCurrencyItem,
            options: const [('IDR', 'IDR', 'IDR'), ('USD', 'USD', 'USD')],
            selected: draft.currency,
            onSelected: (c) => apply((d) => d.withBaseCurrency(c)),
          ),
        ),
        section(
          l10n.setupPayday,
          ChoiceRow(
            idPrefix: SemanticsIds.setupFrequencyItem,
            options: [
              (Frequency.monthly, 'monthly', l10n.freqMonthly),
              (Frequency.biweekly, 'biweekly', l10n.freqBiweekly),
              (Frequency.weekly, 'weekly', l10n.freqWeekly),
              (Frequency.daily, 'daily', l10n.freqDaily),
            ],
            selected: draft.frequency,
            onSelected: (f) => apply((d) => d.copyWith(frequency: f)),
          ),
        ),
        ...switch (draft.frequency) {
          Frequency.monthly => [
            section(
              l10n.setupMonthDay,
              _DayGrid(
                selected: draft.monthDay,
                onSelected: (day) => apply((d) => d.copyWith(monthDay: day)),
              ),
            ),
          ],
          Frequency.weekly => [
            section(
              l10n.setupWeekday,
              ChoiceRow(
                idPrefix: SemanticsIds.setupWeekdayItem,
                options: [
                  for (var day = 1; day <= 7; day++)
                    // 1 January 2024 was a Monday, DateTime's weekday 1.
                    (
                      day,
                      '$day',
                      DateFormat.E(
                        l10n.localeName,
                      ).format(DateTime(2024, 1, day)),
                    ),
                ],
                selected: draft.weekday,
                onSelected: (day) => apply((d) => d.copyWith(weekday: day)),
              ),
            ),
          ],
          // Two weeks cannot be told from a weekday alone: ask for a date.
          Frequency.biweekly => [
            section(
              l10n.setupNextDate,
              Semantics(
                identifier: SemanticsIds.setupDateButton,
                child: OutlinedButton(
                  onPressed: () async {
                    final today = DateUtils.dateOnly(DateTime.now());
                    final first = today.subtract(const Duration(days: 13));
                    final last = today.add(const Duration(days: 14));
                    // A date picked weeks ago would be outside the range.
                    var shown = draft.biweeklyDate ?? today;
                    if (shown.isBefore(first) || shown.isAfter(last)) {
                      shown = today;
                    }
                    final date = await showDatePicker(
                      context: context,
                      initialDate: shown,
                      firstDate: first,
                      lastDate: last,
                    );
                    if (date != null) {
                      apply((d) => d.copyWith(biweeklyDate: date));
                    }
                  },
                  child: Text(
                    draft.biweeklyDate == null
                        ? l10n.setupPickDate
                        : MaterialLocalizations.of(
                            context,
                          ).formatMediumDate(draft.biweeklyDate!),
                  ),
                ),
              ),
            ),
          ],
          Frequency.daily => const [],
        },
      ],
    );
  }
}

class _DayGrid extends StatelessWidget {
  const _DayGrid({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      childAspectRatio: 1,
      children: [
        for (var day = 1; day <= 31; day++)
          Semantics(
            identifier: '${SemanticsIds.setupDayItem}.$day',
            selected: day == selected,
            child: TextButton(
              style: TextButton.styleFrom(
                backgroundColor: day == selected
                    ? colors.primary
                    : colors.surface,
                foregroundColor: day == selected
                    ? colors.onPrimary
                    : colors.onSurface,
                minimumSize: Size.zero,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: Theme.of(context).textTheme.labelMedium,
              ),
              onPressed: () => onSelected(day),
              child: Padding(
                padding: const EdgeInsets.all(4),
                // Large text shrinks instead of being cut off.
                child: FittedBox(fit: BoxFit.scaleDown, child: Text('$day')),
              ),
            ),
          ),
      ],
    );
  }
}
