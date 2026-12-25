import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/choice_row.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../../spaces/presentation/space_sheet.dart';
import '../domain/setup_draft.dart';
import 'setup_controller.dart';
import 'setup_step.dart';

/// O02: payday, and the base currency in the corner (FR-ONB-02, 03).
class IncomeScreen extends ConsumerWidget {
  const IncomeScreen({super.key});

  Future<void> _pickDate(BuildContext context, WidgetRef ref) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final first = today.subtract(const Duration(days: 13));
    final last = today.add(const Duration(days: 14));
    // A date picked weeks ago would be outside the range.
    var shown = ref.read(setupControllerProvider).biweeklyDate ?? today;
    if (shown.isBefore(first) || shown.isAfter(last)) shown = today;
    final date = await showDatePicker(
      context: context,
      initialDate: shown,
      firstDate: first,
      lastDate: last,
    );
    if (date == null) return;
    ref
        .read(setupControllerProvider.notifier)
        .apply((d) => d.copyWith(biweeklyDate: date));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final draft = ref.watch(setupControllerProvider);
    final apply = ref.read(setupControllerProvider.notifier).apply;
    final me = ref.watch(sessionControllerProvider).value;
    final inSpace = me?.spaceName != null;

    return SetupStep(
      step: 1,
      title: l10n.setupIncomeTitle,
      subtitle: l10n.setupIncomeHint,
      backId: SemanticsIds.setupBackButton,
      onBack: me == null ? () => context.go('/welcome') : null,
      trailing: Semantics(
        label: l10n.setupCurrency,
        child: ChoiceRow(
          idPrefix: SemanticsIds.setupCurrencyItem,
          options: const [('IDR', 'IDR', 'IDR'), ('USD', 'USD', 'USD')],
          selected: draft.currency,
          onSelected: (c) => apply((d) => d.withBaseCurrency(c)),
        ),
      ),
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
        // A new Space starts here: the way back to the others.
        if (inSpace)
          Semantics(
            identifier: SemanticsIds.setupSpaceButton,
            child: TextButton(
              onPressed: () => showSpaceSheet(context, more: false),
              child: Text(l10n.spacesTitle),
            ),
          ),
        // Without it a signed-in user cannot leave setup.
        if (me != null)
          Semantics(
            identifier: SemanticsIds.setupLogoutButton,
            child: TextButton(
              onPressed: () async {
                ref.read(setupControllerProvider.notifier).drop();
                await ref.read(sessionControllerProvider.notifier).logout();
                // Setup is open to a signed-out user too.
                if (context.mounted) context.go('/welcome');
              },
              child: Text(l10n.logout),
            ),
          ),
      ],
      children: [
        for (final (f, id, label, child) in [
          (
            Frequency.monthly,
            'monthly',
            l10n.freqMonthly,
            SetupDots(
              idPrefix: SemanticsIds.setupDayItem,
              labels: [for (var day = 1; day <= 31; day++) '$day'],
              selected: draft.monthDay,
              onSelected: (day) => apply((d) => d.copyWith(monthDay: day)),
            ),
          ),
          (
            Frequency.biweekly,
            'biweekly',
            l10n.freqBiweekly,
            // Two weeks cannot be told from a weekday alone: ask for a date.
            Semantics(
              identifier: SemanticsIds.setupDateButton,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.surface,
                  side: BorderSide(
                    color: colors.surface.withValues(alpha: 0.4),
                  ),
                ),
                onPressed: () => _pickDate(context, ref),
                child: Text(
                  draft.biweeklyDate == null
                      ? l10n.setupNextDate
                      : MaterialLocalizations.of(
                          context,
                        ).formatMediumDate(draft.biweeklyDate!),
                ),
              ),
            ),
          ),
          (
            Frequency.weekly,
            'weekly',
            l10n.freqWeekly,
            SetupDots(
              idPrefix: SemanticsIds.setupWeekdayItem,
              labels: [
                for (var day = 1; day <= 7; day++)
                  // 1 January 2024 was a Monday, DateTime's weekday 1.
                  DateFormat.E(l10n.localeName).format(DateTime(2024, 1, day)),
              ],
              selected: draft.weekday,
              onSelected: (day) => apply((d) => d.copyWith(weekday: day)),
            ),
          ),
          (Frequency.daily, 'daily', l10n.freqDaily, null),
        ])
          SetupChoice(
            id: '${SemanticsIds.setupFrequencyItem}.$id',
            title: label,
            selected: draft.frequency == f,
            onTap: () => apply((d) => d.copyWith(frequency: f)),
            child: child,
          ),
      ],
    );
  }
}
