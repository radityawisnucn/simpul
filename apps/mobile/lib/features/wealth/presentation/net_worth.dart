import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/states.dart';
import '../../../core/api_error.dart';
import '../../../core/design/fit_line.dart';
import '../../../core/design/joined_group.dart' show AmountText;
import '../../../core/design/loading.dart';
import '../../../core/design/quiet_tap.dart';
import '../../../core/design/row_card.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../domain/asset.dart';
import '../domain/money_kind.dart';
import 'kind_menu.dart';
import 'wealth_controller.dart';

/// The Wallets' total in the currency picked on the toggle, as the server
/// converted it (`/wealth/summary`, BR-32). Null on the base currency, on
/// sample data, and until the summary arrives or when it failed: the screens
/// keep the base figure meanwhile.
final convertedTotalProvider = Provider<WealthSummary?>((ref) {
  if (ref.watch(serverUserProvider) == null) return null;
  final shown = ref.watch(shownCurrencyProvider);
  if (shown == ref.watch(moneyViewProvider.select((v) => v.currency))) {
    return null;
  }
  return ref.watch(wealthSummaryProvider(shown)).value;
});

/// The rate the Wallets' total shows under it: the converted summary's, else
/// the one of the Wallets themselves. Null when the total names none.
final totalFxProvider = Provider<FxStamp?>((ref) {
  final converted = ref.watch(convertedTotalProvider);
  return converted == null
      ? ref.watch(moneyViewProvider.select((v) => v.fx))
      : converted.fx;
});

/// IDR or USD for every figure that follows the toggle. The caller hides it
/// where nothing converts (a demo calls no server, D-75). [idPrefix] keeps
/// ids apart per screen.
class DisplayCurrencyToggle extends ConsumerWidget {
  const DisplayCurrencyToggle({super.key, required this.idPrefix});

  final String idPrefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = ref.watch(shownCurrencyProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // 32 high on screen, 48 to the finger.
    return SizedBox(
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            top: 8,
            bottom: 8,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final code in const ['IDR', 'USD'])
                Semantics(
                  identifier: '$idPrefix.${code.toLowerCase()}',
                  button: true,
                  selected: code == shown,
                  child: QuietTap(
                    onTap: () =>
                        ref.read(displayCurrencyProvider.notifier).pick(code),
                    builder: (context, focused) => Container(
                      key: focused ? const ValueKey('currency.focus') : null,
                      height: 28,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 10,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: code == shown ? colors.surface : null,
                        borderRadius: BorderRadius.circular(14),
                        border: focused
                            ? Border.all(color: colors.primary, width: 2)
                            : null,
                      ),
                      child: Text(
                        code,
                        textScaler: MediaQuery.textScalerOf(
                          context,
                        ).clamp(maxScaleFactor: 1.2),
                        style: theme.textTheme.labelMedium!.copyWith(
                          color: code == shown
                              ? colors.onSurface
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The message a failed summary deserves, with the way out: retry, or back to
/// the base currency when only the rate is missing (503 `FX_UNAVAILABLE`).
class SummaryProblem extends ConsumerWidget {
  const SummaryProblem({
    super.key,
    required this.error,
    required this.textId,
    required this.retryId,
    required this.baseId,
  });

  final Object error;
  final String textId;
  final String retryId;
  final String baseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unavailable = problemCode(error) == 'FX_UNAVAILABLE';
    if (!unavailable) {
      return FailedLine(
        text: l10n.wealthSummaryFailed,
        textId: textId,
        retryId: retryId,
        onRetry: () => ref.invalidate(wealthSummaryProvider),
      );
    }
    final base = ref.watch(moneyViewProvider.select((v) => v.currency));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Semantics(
          identifier: textId,
          liveRegion: true,
          child: Text(
            l10n.wealthFxUnavailable,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            Semantics(
              identifier: retryId,
              container: true,
              child: FilledButton(
                onPressed: () => ref.invalidate(wealthSummaryProvider),
                child: Text(l10n.moneyRetry),
              ),
            ),
            if (ref.watch(shownCurrencyProvider) != base)
              Semantics(
                identifier: baseId,
                container: true,
                child: OutlinedButton(
                  onPressed: () =>
                      ref.read(displayCurrencyProvider.notifier).pick(null),
                  child: Text(l10n.wealthShowCurrency(base)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The toggle asks for a currency whose figure failed, so the Home total is
/// still the base one.
final totalInBaseProvider = Provider<bool>((ref) {
  if (ref.watch(serverUserProvider) == null) return false;
  final shown = ref.watch(shownCurrencyProvider);
  if (shown == ref.watch(moneyViewProvider.select((v) => v.currency))) {
    return false;
  }
  final summary = ref.watch(wealthSummaryProvider(shown));
  return summary.value == null && summary.hasError;
});

/// The way to Overview: on the net worth card, or in the top row of Home for a
/// demo that has no such card.
class OverviewButton extends StatelessWidget {
  const OverviewButton({super.key, required this.background});

  final Color background;

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: SemanticsIds.homeOverviewButton,
    child: IconButton(
      tooltip: AppLocalizations.of(context).homeOverview,
      onPressed: () => context.push('/overview'),
      style: IconButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        backgroundColor: background,
        fixedSize: const Size.square(44),
      ),
      icon: const Icon(Icons.dashboard_outlined, size: 20),
    ),
  );
}

/// Home: net worth in the shown currency and the way to Overview. The title
/// drops down what counts in it (ADR-0039). Server users only.
class NetWorthCard extends ConsumerStatefulWidget {
  const NetWorthCard({super.key});

  static const kinds = 'net';

  @override
  ConsumerState<NetWorthCard> createState() => _NetWorthCardState();
}

class _NetWorthCardState extends ConsumerState<NetWorthCard> with KeepsSummary {
  @override
  Widget build(BuildContext context) {
    const kinds = NetWorthCard.kinds;
    if (ref.watch(serverUserProvider) == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final summary = watchSummary();
    final s = summary.value;
    final view = ref.watch(moneyViewProvider);
    final assets =
        ref.watch(assetsProvider(ref.watch(sessionUserProvider))).value ??
        const <Asset>[];
    final held = heldKinds(view.wallets, assets);
    final hidden = ref.watch(hiddenKindsProvider(kinds)).intersection(held);
    final totals = s == null || hidden.isEmpty
        ? const <MoneyKind, int>{}
        : kindTotals(view.wallets, assets, s, (s.fx ?? view.fx)?.rate);

    return SimpulCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 10, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: KindMenu(
                      id: SemanticsIds.homeNetKindsButton,
                      screen: kinds,
                      title: l10n.wealthNet,
                      style: theme.textTheme.titleMedium!,
                      held: held,
                    ),
                  ),
                ),
                OverviewButton(
                  background: theme.colorScheme.secondaryContainer,
                ),
              ],
            ),
            if (s != null) ...[
              Semantics(
                identifier: SemanticsIds.homeNetWorthText,
                child: FitLine(
                  style: theme.textTheme.headlineSmall!,
                  child: AmountText(
                    smooth: true,
                    // Without a rate the kinds cannot be told apart.
                    totals == null
                        ? '-'
                        : formatMoney(
                            netWithout(s.netMinor, totals, hidden),
                            s.currency,
                            l10n.localeName,
                          ),
                    style: theme.textTheme.headlineSmall!,
                  ),
                ),
              ),
              // Its line is always there: no filter changes the height.
              Text(
                kindsNote(l10n, hidden, held) ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
            ] else if (summary.isLoading)
              Loading(
                label: l10n.wealthLoading,
                onRetry: () => ref.invalidate(wealthSummaryProvider),
                // As high as the figure.
                child: FitLine(
                  style: theme.textTheme.headlineSmall!,
                  child: const Bone(width: 148, height: 22, radius: 8),
                ),
              )
            else
              SummaryProblem(
                error: summary.error!,
                textId: SemanticsIds.homeNetWorthErrorText,
                retryId: SemanticsIds.homeNetWorthRetryButton,
                baseId: SemanticsIds.homeNetWorthBaseButton,
              ),
          ],
        ),
      ),
    );
  }
}
