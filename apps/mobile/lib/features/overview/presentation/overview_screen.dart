import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/motion.dart';
import '../../budgets/domain/goal_parts.dart';
import '../../auth/presentation/session_controller.dart';
import '../../../core/design/loading.dart';
import '../../../core/design/sheet.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../activity/presentation/spending_chart.dart';
import '../../bills/domain/bill.dart';
import '../../bills/presentation/bill_mark.dart';
import '../../bills/presentation/bills_controller.dart';
import '../../home/presentation/home_tiles.dart' show showBudgetsSheet;
import '../../money/data/money_repository.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/categories.dart';
import '../../report/domain/category_report.dart';
import '../../report/domain/month_report.dart';
import '../../report/domain/span.dart';
import '../../report/presentation/foreign_note.dart';
import '../../report/presentation/report_screen.dart' show monthReportProvider;
import '../../report/presentation/trend_card.dart' show Month;
import '../../setup/domain/money.dart';
import '../../streak/presentation/streak_provider.dart';
import '../../wealth/domain/asset.dart' show formatPercent, shareTenths;
import '../../wealth/presentation/wealth_controller.dart';
import '../domain/daily_spending.dart';
import 'overview_tiles.dart';

/// Reloads after a journal is recorded.
final dailySpendingProvider = FutureProvider.autoDispose
    .family<DailySpending, Month>((ref, m) {
      final user = ref.watch(serverUserProvider);
      if (user != null) {
        ref.watch(serverMoneyProvider(user).select((v) => v.value));
      }
      return ref.watch(moneyRepositoryProvider).dailySpending(m.$1, m.$2);
    }, retry: (_, _) => null);

/// One tile per question about this month; a report opens in a sheet, the rest
/// go to their page (ADR-0032, ADR-0046). A tile whose figure is not there yet is left out.
class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final theme = Theme.of(context);
    final hues = chartHues(theme.brightness);
    final view = ref.watch(moneyViewProvider);
    final server = ref.watch(serverUserProvider) != null;
    final month = currentMonth();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    String money(int minor, [String? currency]) =>
        formatMoney(minor, currency ?? view.currency, locale);
    String percent(int part, int whole) =>
        formatPercent(shareTenths(part, whole), locale, signed: false);

    final envelopes = envelopesOf(view);
    final limits = envelopes.where((e) => !e.target).toList();
    final goals = envelopes.where((e) => e.target).toList();

    // The sample never calls the server (D-75).
    final daily = server ? ref.watch(dailySpendingProvider(month)) : null;
    final report = server
        ? ref.watch(
            categoryReportProvider((
              monthSpan(month.$1, month.$2),
              null,
              false,
            )),
          )
        : null;
    final flowLoad = server ? ref.watch(monthReportProvider(month)) : null;
    final flow = server
        ? flowLoad!.value
        : MonthReport(
            currency: view.currency,
            inflowMinor: view.incomeMinor,
            outflowMinor: view.spentMinor,
          );
    final days = daily?.value;
    final loads = [?daily, ?report, ?flowLoad];
    final user = ref.watch(sessionUserProvider);
    final billsLoad = ref.watch(billsProvider(user));
    // Its tile is left out while it loads; a failure is not "no bills".
    final failed = [...loads, billsLoad].any(
      // Asked again, it still holds the last error.
      (l) => l.hasError && !l.hasValue && !l.isLoading,
    );
    final loading = loads.any((l) => l.isLoading && !l.hasValue);
    void again() {
      ref.invalidate(dailySpendingProvider(month));
      ref.invalidate(
        categoryReportProvider((monthSpan(month.$1, month.$2), null, false)),
      );
      ref.invalidate(monthReportProvider(month));
      if (billsLoad.hasError) ref.invalidate(billsProvider(user));
    }

    final slices = slicesOf([
      if (server)
        for (final i in report!.value?.items ?? const [])
          (
            label: i.code == null
                ? l10n.activityNoCategory
                : categoryName(l10n, i.code!),
            minor: i.spentMinor,
          )
      else
        for (final e in limits)
          (label: e.name, minor: e.limitMinor - e.remainingMinor),
    ], top: 3);
    final net = server
        ? ref.watch(wealthSummaryProvider(view.currency)).value
        : null;
    final bills = billsLoad.value?.bills ?? const <Bill>[];
    final streak = ref.watch(streakProvider(month)).value;

    final free = view.freeFundsMinor;
    final tiles = [
      // Without Budgets the tile on top already says it.
      if (limits.isNotEmpty)
        OverviewTile(
          id: SemanticsIds.overviewFreeTile,
          title: l10n.freeFunds,
          onTap: () =>
              free > 0 ? context.push('/allocate') : context.go('/wallet'),
          children: [
            TileFigure(
              money(free),
              note: switch (view.safePerDayMinor) {
                final int perDay when free >= 0 => l10n.overviewSafe(
                  money(perDay),
                ),
                _ => null,
              },
            ),
          ],
        ),
      if (slices.isNotEmpty)
        () {
          final total = slices.fold(0, (sum, s) => sum + s.minor);
          String name(Slice s) => s.label ?? l10n.activityOther;
          return OverviewTile(
            id: SemanticsIds.overviewCategoryTile,
            title: l10n.overviewCategory,
            onTap: () => _showSpending(context),
            children: [
              TileFigure(
                money(slices.first.minor, report?.value?.currency),
                note:
                    '${name(slices.first)} · '
                    '${percent(slices.first.minor, total)}',
              ),
              const SizedBox(height: 10),
              if (slices.length > 1)
                PartsMap(
                  slices: slices,
                  name: name,
                  // The rest together is grey, as on the donut.
                  color: (i) => slices[i].label == null
                      ? theme.colorScheme.outline
                      : hues[i],
                ),
            ],
          );
        }(),
      if (flow != null && (flow.inflowMinor != 0 || flow.outflowMinor != 0))
        () {
          final top = math.max(
            math.max(flow.inflowMinor, flow.outflowMinor),
            1,
          );
          return OverviewTile(
            id: SemanticsIds.overviewFlowTile,
            title: l10n.overviewFlow,
            onTap: () => context.push('/report'),
            children: [
              TileFigure(
                money(flow.netMinor, flow.currency),
                note: flow.inflowMinor > 0 && flow.netMinor >= 0
                    ? l10n.overviewSaved(
                        percent(flow.netMinor, flow.inflowMinor),
                      )
                    : l10n.overviewNet,
              ),
              const SizedBox(height: 4),
              FlowBar(
                label:
                    '${l10n.reportInflow} '
                    '${money(flow.inflowMinor, flow.currency)}',
                part: flow.inflowMinor / top,
                color: hues[3],
              ),
              FlowBar(
                label:
                    '${l10n.reportOutflow} '
                    '${money(flow.outflowMinor, flow.currency)}',
                part: flow.outflowMinor / top,
                color: theme.colorScheme.outline,
              ),
            ],
          );
        }(),
      if (goals.isNotEmpty)
        () {
          final saved = goals.fold(0, (sum, g) => sum + g.coveredMinor);
          final all = goals.fold(0, (sum, g) => sum + g.limitMinor);
          return OverviewTile(
            id: SemanticsIds.overviewGoalsTile,
            title: l10n.targetsTitle,
            onTap: () => context.go('/goals'),
            children: [
              TileFigure(
                money(saved),
                note: all > 0 ? l10n.targetOf(money(all)) : null,
              ),
              for (final g in goals.take(3))
                FlowBar(
                  label: g.name,
                  part: g.limitMinor > 0 ? g.coveredMinor / g.limitMinor : 0,
                  color: hues[0],
                ),
            ],
          );
        }(),
      if (bills.any((b) => b.active && b.kind == BillKind.expense))
        () {
          final next = bills
              .where((b) => b.active && b.kind == BillKind.expense)
              .reduce((a, b) => b.nextDue.isBefore(a.nextDue) ? b : a);
          return OverviewTile(
            id: SemanticsIds.overviewBillsTile,
            title: l10n.navBills,
            onTap: () => context.push('/bills'),
            children: [
              TileFigure(
                money(unpaidThisMonth(bills, today, view.currency)),
                note: l10n.overviewBillsLeft,
              ),
              const SizedBox(height: 10),
              Row(
                spacing: 8,
                children: [
                  BillMark(
                    name: next.name,
                    color: theme.colorScheme.outline,
                    size: 24,
                  ),
                  Flexible(
                    child: Text(next.name, style: theme.textTheme.titleSmall),
                  ),
                ],
              ),
              Text(
                '${DateFormat.MMMd(locale).format(next.nextDue)} · '
                '${money(next.amountMinor, next.currency)}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          );
        }(),
      if (net != null)
        OverviewTile(
          id: SemanticsIds.overviewNetTile,
          title: l10n.wealthNet,
          onTap: () => context.go('/wallet/assets'),
          children: [
            TileFigure(money(net.netMinor, net.currency)),
            const SizedBox(height: 10),
            Text(
              '${l10n.navWallet} ${money(net.accountsMinor, net.currency)}',
              style: theme.textTheme.bodySmall,
            ),
            if (net.investmentsMinor != 0)
              Text(
                '${l10n.overviewAssets} '
                '${money(net.investmentsMinor, net.currency)}',
                style: theme.textTheme.bodySmall,
              ),
            if (net.debtsMinor != 0)
              Text(
                '${l10n.overviewDebts} ${money(net.debtsMinor, net.currency)}',
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
      if (streak != null)
        OverviewTile(
          id: SemanticsIds.overviewStreakTile,
          title: l10n.streakTitle,
          onTap: () => context.push('/streak'),
          children: [
            TileFigure(
              l10n.streakCount(streak.current),
              note: streak.recordedToday
                  ? l10n.overviewStreakDone
                  : l10n.overviewStreakOpen,
            ),
          ],
        ),
    ];
    // Side by side only while the words fit.
    final columns = MediaQuery.textScalerOf(context).scale(14) > 19 ? 1 : 2;

    return SimpulPage(
      title: '${l10n.overviewTitle} · ${DateFormat.MMMM(locale).format(now)}',
      backId: SemanticsIds.overviewBackButton,
      onBack: () => context.canPop() ? context.pop() : context.go('/home'),
      children: [
        _LeftTile(
          left: leftInBudgets(view),
          spent: view.spentMinor,
          hasBudgets: limits.isNotEmpty,
          free: view.freeFundsMinor,
          daysLeft: view.periodEnd == null
              ? null
              : DateTime.utc(
                      view.periodEnd!.year,
                      view.periodEnd!.month,
                      view.periodEnd!.day,
                    )
                    .difference(
                      DateTime.utc(today.year, today.month, today.day),
                    )
                    .inDays,
          money: money,
        ),
        const SizedBox(height: 10),
        if (failed)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                container: true,
                identifier: SemanticsIds.overviewErrorText,
                liveRegion: true,
                child: Text(l10n.overviewFailed),
              ),
              Semantics(
                container: true,
                identifier: SemanticsIds.overviewRetryButton,
                child: TextButton(
                  onPressed: again,
                  child: Text(l10n.moneyRetry),
                ),
              ),
            ],
          )
        else if (loading)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Loading(
              onRetry: again,
              child: const SkeletonCard(
                children: [Bone(height: 96, radius: 12)],
              ),
            ),
          ),
        if (daily?.value case final d?) ...[
          OverviewTile(
            id: SemanticsIds.overviewTrendTile,
            title: l10n.overviewTrend,
            trailing: switch (d.changeTenths) {
              final int c => l10n.overviewChange(
                formatPercent(c, locale),
                DateFormat.MMMM(
                  locale,
                ).format(DateTime(now.year, now.month - 1)),
              ),
              null => null,
            },
            onTap: () => context.push('/report'),
            children: [
              TileFigure(money(d.spentMinor, d.currency)),
              if (d.days.any((x) => x != 0) || d.before.any((x) => x != 0))
                TrendArea(
                  now: cumulative(d.days),
                  before: d.before.any((x) => x != 0)
                      ? cumulative(d.before)
                      : const [],
                  nowLabel: DateFormat.MMM(locale).format(now),
                  beforeLabel: DateFormat.MMM(
                    locale,
                  ).format(DateTime(now.year, now.month - 1)),
                  color: hues[0],
                )
              else
                Text(
                  l10n.overviewSpendingNone,
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        for (var i = 0; i < tiles.length; i += columns)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: i + 1 < tiles.length && columns == 2
                ? IntrinsicHeight(
                    child: Row(
                      spacing: 10,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: tiles[i]),
                        Expanded(child: tiles[i + 1]),
                      ],
                    ),
                  )
                : tiles[i],
          ),
        ForeignNote(
          excluded:
              (days?.foreignExcluded ?? false) ||
              (flow?.foreignExcluded ?? false),
          // The daily range holds this month too, so its count comes first.
          count: days?.excludedCount ?? flow?.excludedCount ?? 0,
          approximated:
              (days?.approximated ?? false) || (flow?.approximated ?? false),
        ),
      ],
    );
  }
}

/// The month by category, each opening its transactions.
Future<void> _showSpending(BuildContext context) {
  final router = GoRouter.of(context);
  var kind = FlowKind.all;
  return showSimpulSheet<void>(context, tall: true, (context) {
    final l10n = AppLocalizations.of(context);
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.overviewCategoryCloseButton,
        onClose: () => Navigator.pop(context),
        middle: Text(
          l10n.overviewCategory,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      children: [
        StatefulBuilder(
          builder: (context, setState) => SpendingChart(
            key: ValueKey(kind),
            kind: kind,
            onKind: (k) => setState(() => kind = k),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            router.go('/activity');
          },
          child: Text(l10n.seeAll),
        ),
      ],
    );
  });
}

/// What the Budgets still hold; the part already spent runs behind the text.
class _LeftTile extends StatelessWidget {
  const _LeftTile({
    required this.left,
    required this.spent,
    required this.hasBudgets,
    required this.free,
    required this.daysLeft,
    required this.money,
  });

  final int left;
  final int spent;
  final bool hasBudgets;
  final int free;

  /// Until the income period ends; null when it is not known.
  final int? daysLeft;
  final String Function(int minor) money;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final all = spent + left;
    final title = [
      hasBudgets ? l10n.overviewLeft : l10n.freeFunds,
      if (daysLeft != null && daysLeft! >= 0) l10n.overviewDays(daysLeft!),
    ].join(' · ');

    return MergeSemantics(
      child: Semantics(
        identifier: SemanticsIds.overviewLeftTile,
        button: true,
        child: PressScale(
          child: Material(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: hasBudgets
                  ? () => showBudgetsSheet(context, null)
                  : () => context.push('/budgets'),
              child: FilledPart(
                part: !hasBudgets || spent <= 0
                    ? 0
                    : all > spent
                    ? spent / all
                    : 1,
                child: (ink) => SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleSmall!.copyWith(
                            color: ink,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            money(hasBudgets ? left : free),
                            style: theme.textTheme.displaySmall!.copyWith(
                              color: ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.overviewSpent(money(spent)),
                          style: theme.textTheme.bodySmall!.copyWith(
                            color: ink,
                          ),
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
