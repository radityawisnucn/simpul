import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/pair_switch.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../../spaces/presentation/space_menu.dart';
import '../domain/setup_draft.dart';
import 'setup_controller.dart';
import 'setup_step.dart';

/// O02: payday, and the base currency in the corner (FR-ONB-02, 03).
class IncomeScreen extends ConsumerWidget {
  const IncomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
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
      trailing: PairSwitch(
        id: SemanticsIds.setupCurrencyButton,
        label: l10n.setupCurrency,
        options: const (('IDR', 'IDR', 'IDR'), ('USD', 'USD', 'USD')),
        selected: draft.currency,
        onChanged: (c) => apply((d) => d.withBaseCurrency(c)),
      ),
      actions: [
        Semantics(
          identifier: SemanticsIds.setupNextButton,
          child: FilledButton(
            // A two-week cycle means nothing without a date (FR-ONB-03).
            onPressed:
                draft.frequency == Frequency.biweekly &&
                    !_upcoming(draft.biweeklyDate)
                ? null
                : () => context.go('/setup/wallets'),
            child: Text(l10n.next),
          ),
        ),
        // A new Space starts here: the way back to the others.
        if (inSpace)
          Semantics(
            identifier: SemanticsIds.setupSpaceButton,
            child: Builder(
              builder: (button) => TextButton(
                onPressed: () => showSpaceMenu(button, more: false),
                child: Text(l10n.spacesTitle),
              ),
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
            _NextPayday(
              picked: draft.biweeklyDate,
              onPicked: (date) => apply((d) => d.copyWith(biweeklyDate: date)),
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

/// Still ahead: a date picked days ago would send a payday in the past.
bool _upcoming(DateTime? date) =>
    date != null && !date.isBefore(DateUtils.dateOnly(DateTime.now()));

/// The next two weeks, one of which holds the next payday.
class _NextPayday extends StatelessWidget {
  const _NextPayday({required this.picked, required this.onPicked});

  final DateTime? picked;
  final ValueChanged<DateTime> onPicked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ink = theme.colorScheme.surface;
    final now = DateTime.now();
    final days = [
      for (var i = 0; i < 14; i++) DateTime(now.year, now.month, now.day + i),
    ];
    final material = MaterialLocalizations.of(context);
    final weekday = DateFormat.E(l10n.localeName);
    final at = picked == null ? -1 : days.indexOf(picked!);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: ink.withValues(alpha: 0.75),
    );
    return Column(
      children: [
        Text(
          at < 0
              ? l10n.setupNextDate
              : '${l10n.setupNextDate} · ${material.formatMediumDate(days[at])}',
          textAlign: TextAlign.center,
          style: muted,
        ),
        const SizedBox(height: 10),
        // Read out with each date below.
        ExcludeSemantics(
          child: Row(
            children: [
              for (final day in days.take(7))
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(weekday.format(day), style: muted),
                  ),
                ),
            ],
          ),
        ),
        SetupDots(
          idPrefix: SemanticsIds.setupDateItem,
          labels: [for (final day in days) '${day.day}'],
          spoken: [for (final day in days) material.formatFullDate(day)],
          selected: at + 1,
          onSelected: (i) => onPicked(days[i - 1]),
        ),
      ],
    );
  }
}
