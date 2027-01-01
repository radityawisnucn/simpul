import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/scrim.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../../bills/domain/bill.dart';
import '../../bills/presentation/bills_controller.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../domain/tour.dart';
import 'tour_controller.dart';

/// Puts the tour above the whole app (FR-ONB-15). Built from Flutter's own
/// widgets, no tour package (ADR-0018).
class TourOverlay extends ConsumerStatefulWidget {
  const TourOverlay({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<TourOverlay> createState() => _TourOverlayState();
}

class _TourOverlayState extends ConsumerState<TourOverlay> {
  void _maybeStart() => ref.read(tourProvider.notifier).maybeStart();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeStart());
  }

  @override
  Widget build(BuildContext context) {
    // The user, their money and their bills all arrive at different times.
    ref.listen(sessionControllerProvider, (_, _) => _maybeStart());
    ref.listen(moneyViewProvider, (_, _) => _maybeStart());
    ref.listen(
      billsProvider(ref.watch(sessionUserProvider)),
      (_, _) => _maybeStart(),
    );
    final tour = ref.watch(tourProvider);

    return Stack(
      children: [
        widget.child,
        if (tour != null && !tour.recording)
          Positioned.fill(
            child: tour.summary ? const _Summary() : _Step(tour: tour),
          ),
      ],
    );
  }
}

class _Step extends ConsumerWidget {
  const _Step({required this.tour});

  final TourState tour;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final controller = ref.read(tourProvider.notifier);
    final step = tour.step!;
    final following = tour.index + 1 < tour.steps.length
        ? tour.steps[tour.index + 1]
        : null;
    final nextLabel = switch (following) {
      TourStep.budgets => l10n.tourNextTo(l10n.tourPlaceBudgets),
      TourStep.targets => l10n.tourNextTo(l10n.tourPlaceTargets),
      TourStep.bills => l10n.tourNextTo(l10n.tourPlaceBills),
      _ => l10n.tourFinish,
    };
    final (title, body) = tour.recorded
        ? (l10n.tourRecordedTitle, l10n.tourRecordedBody)
        : switch (step) {
            TourStep.record => (l10n.tourRecordTitle, l10n.tourRecordBody),
            TourStep.budgets => (l10n.tourBudgetsTitle, l10n.tourBudgetsBody),
            TourStep.targets => (l10n.tourTargetsTitle, l10n.tourTargetsBody),
            TourStep.bills => (l10n.tourBillsTitle, l10n.tourBillsBody),
          };
    final choosing = step == TourStep.record && !tour.recorded;

    return Material(
      color: scrim,
      child: SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: SimpulPage.maxWidth),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Semantics(
                identifier: SemanticsIds.tourCard,
                container: true,
                // Without it the buttons fold into the card's own node.
                explicitChildNodes: true,
                child: Material(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l10n
                                  .tourStepOf(tour.index + 1, tour.steps.length)
                                  .toUpperCase(),
                              style: theme.textTheme.labelSmall!.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            Semantics(
                              identifier: SemanticsIds.tourSkipButton,
                              child: TextButton(
                                onPressed: controller.skip,
                                child: Text(l10n.tourSkip),
                              ),
                            ),
                          ],
                        ),
                        Semantics(
                          header: true,
                          child: Text(title, style: theme.textTheme.titleLarge),
                        ),
                        Text(
                          body,
                          style: theme.textTheme.bodyLarge!.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 8,
                          children: [
                            if (choosing) ...[
                              Semantics(
                                identifier: SemanticsIds.tourNextButton,
                                child: TextButton(
                                  onPressed: controller.next,
                                  child: Text(l10n.tourNext),
                                ),
                              ),
                              Semantics(
                                identifier: SemanticsIds.tourRecordButton,
                                child: FilledButton(
                                  onPressed: controller.startRecording,
                                  child: Text(l10n.tourRecordButton),
                                ),
                              ),
                            ] else
                              Semantics(
                                identifier: SemanticsIds.tourNextButton,
                                child: FilledButton(
                                  onPressed: controller.next,
                                  child: Text(nextLabel),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// T06: what the user has set up, and where to go from here.
class _Summary extends ConsumerWidget {
  const _Summary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final view = ref.watch(moneyViewProvider);
    final bills =
        ref.watch(billsProvider(ref.watch(sessionUserProvider))).value?.bills ??
        const <Bill>[];
    final envelopes = envelopesOf(view);
    final controller = ref.read(tourProvider.notifier);
    String money(int minor) =>
        formatMoney(minor, view.currency, l10n.localeName);

    final today = DateUtils.dateOnly(ref.watch(billsClockProvider)());
    final upcoming =
        ([...bills]..sort((a, b) => a.nextDue.compareTo(b.nextDue)))
            .where((b) => !b.nextDue.isBefore(today))
            .firstOrNull;

    Widget row(String id, String title, String note, String? amount) =>
        Semantics(
          identifier: '${SemanticsIds.tourSummaryItem}.$id',
          container: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      if (note.isNotEmpty) Text(note, style: muted),
                    ],
                  ),
                ),
                if (amount != null)
                  Text(amount, style: theme.textTheme.titleMedium),
              ],
            ),
          ),
        );

    Widget tile(String id, String title, String note, VoidCallback onTap) =>
        Expanded(
          child: Semantics(
            identifier: id,
            button: true,
            child: Material(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelLarge,
                      ),
                      Text(note, textAlign: TextAlign.center, style: muted),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

    // The page is no route: its own boundary keeps each control a node.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Material(
        color: theme.scaffoldBackgroundColor,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: SimpulPage.maxWidth),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.tourDoneTitle,
                        style: theme.textTheme.headlineMedium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.tourDoneBody,
                      style: theme.textTheme.bodyLarge!.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    RowCard(
                      children: [
                        row(
                          'wallets',
                          l10n.tourSummaryWallets(view.wallets.length),
                          view.wallets.isEmpty ? l10n.tourSummaryNone : '',
                          money(view.totalMinor),
                        ),
                        if (envelopes.isNotEmpty)
                          row(
                            'budgets',
                            l10n.tourSummaryBudgets(envelopes.length),
                            l10n.tourSummaryBudgetsNote,
                            money(
                              envelopes.fold(
                                0,
                                (sum, e) => sum + e.remainingMinor,
                              ),
                            ),
                          ),
                        if (bills.isNotEmpty)
                          row(
                            'bills',
                            l10n.tourSummaryBills(bills.length),
                            upcoming == null
                                ? l10n.tourSummaryNone
                                : l10n.tourSummaryBillsNext(
                                    DateFormat.MMMd(
                                      l10n.localeName,
                                    ).format(upcoming.nextDue),
                                  ),
                            upcoming == null
                                ? null
                                : money(upcoming.amountMinor),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.tourWhenReady,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      spacing: 8,
                      children: [
                        tile(
                          SemanticsIds.tourMoreWalletButton,
                          l10n.tourMoreWallet,
                          l10n.tourMoreWalletNote,
                          () => _leave(ref, '/wallet'),
                        ),
                        tile(
                          SemanticsIds.tourMoreAssetsButton,
                          l10n.tourMoreAssets,
                          l10n.tourMoreAssetsNote,
                          () => _leave(ref, '/wallet/assets'),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Semantics(
                      identifier: SemanticsIds.tourDoneHomeButton,
                      child: FilledButton(
                        onPressed: controller.finish,
                        child: Text(l10n.tourOpenHome),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.tourReplayHint,
                      textAlign: TextAlign.center,
                      style: muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _leave(WidgetRef ref, String path) async {
    await ref.read(tourProvider.notifier).finish();
    ref.read(routerProvider).go(path);
  }
}
