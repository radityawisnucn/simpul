import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/loading.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../home/presentation/home_blocks.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../domain/month_report.dart';
import 'foreign_note.dart';
import 'ratio_card.dart';
import 'trend_card.dart';

/// A calendar month's report; reloads after a journal is recorded.
final monthReportProvider = FutureProvider.autoDispose
    .family<MonthReport, Month>((ref, m) {
      final user = ref.watch(serverUserProvider);
      if (user != null) {
        ref.watch(serverMoneyProvider(user).select((m) => m.value));
      }
      return ref.watch(moneyRepositoryProvider).monthReport(m.$1, m.$2);
    }, retry: (_, _) => null);

/// What came in and went out in a calendar month, this one first.
// shortcut: months follow the phone's date, not the profile's timezone; the
// two differ only around midnight on the 1st. Use the profile's when it
// matters.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  final _now = DateTime.now();
  late Month _month = (_now.year, _now.month);

  bool get _current => _month == (_now.year, _now.month);

  void _step(int by) {
    final d = DateTime(_month.$1, _month.$2 + by);
    setState(() => _month = (d.year, d.month));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final server = ref.watch(serverUserProvider) != null;
    final view = ref.watch(moneyViewProvider);
    // The sample never calls the server (D-75); it has this month only.
    final report = server
        ? ref.watch(monthReportProvider(_month))
        : AsyncData(
            MonthReport(
              currency: view.currency,
              inflowMinor: view.incomeMinor,
              outflowMinor: view.spentMinor,
            ),
          );

    Widget step(String id, IconData icon, String tip, VoidCallback? onTap) =>
        Semantics(
          identifier: id,
          child: IconButton(icon: Icon(icon), tooltip: tip, onPressed: onTap),
        );

    Widget line(String label, String id, String amount) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: SizedBox(
        width: double.infinity,
        // Under each other once they no longer fit side by side.
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          children: [
            Text(label, style: theme.textTheme.bodyLarge),
            Semantics(
              identifier: id,
              child: Text(amount, style: theme.textTheme.titleMedium),
            ),
          ],
        ),
      ),
    );

    return SimpulPage(
      title: l10n.moreReport,
      backIcon: Icons.close,
      backId: SemanticsIds.reportBackButton,
      onBack: context.canPop() ? () => context.pop() : null,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (server)
              step(
                SemanticsIds.reportPrevButton,
                Icons.chevron_left,
                l10n.reportPrevMonth,
                () => _step(-1),
              )
            else
              const SizedBox(width: 48),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  textAlign: TextAlign.center,
                  DateFormat.yMMMM(
                    l10n.localeName,
                  ).format(DateTime(_month.$1, _month.$2)),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
            if (server)
              step(
                SemanticsIds.reportNextButton,
                Icons.chevron_right,
                l10n.reportNextMonth,
                _current ? null : () => _step(1),
              )
            else
              const SizedBox(width: 48),
          ],
        ),
        if (report.isLoading && !report.hasValue)
          Loading(
            key: ValueKey(_month),
            onRetry: () => ref.invalidate(monthReportProvider(_month)),
            child: const SkeletonRows(3, mark: false),
          )
        else if (report.hasError && !report.hasValue) ...[
          Text(l10n.errorGeneric, textAlign: TextAlign.center),
          Semantics(
            identifier: SemanticsIds.reportRetryButton,
            child: TextButton(
              onPressed: () => ref.invalidate(monthReportProvider(_month)),
              child: Text(l10n.moneyRetry),
            ),
          ),
        ] else if (report.value case final r?) ...[
          SimpulCard(
            child: Column(
              children: [
                line(
                  l10n.reportInflow,
                  SemanticsIds.reportInflowText,
                  formatMoney(r.inflowMinor, r.currency, l10n.localeName),
                ),
                const Divider(height: 1),
                line(
                  l10n.reportOutflow,
                  SemanticsIds.reportOutflowText,
                  formatMoney(r.outflowMinor, r.currency, l10n.localeName),
                ),
                const Divider(height: 1),
                line(
                  l10n.reportNet,
                  SemanticsIds.reportNetText,
                  signedMoney(r.netMinor, r.currency, l10n.localeName),
                ),
              ],
            ),
          ),
          if (r.inflowMinor == 0 && r.outflowMinor == 0)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(l10n.reportEmpty, textAlign: TextAlign.center),
            ),
          ForeignNote(
            excluded: r.foreignExcluded,
            count: r.excludedCount,
            approximated: r.approximated,
          ),
        ],
        if (server)
          TrendCard(
            end: (_now.year, _now.month),
            selected: _month,
            onSelect: (m) => setState(() => _month = m),
          ),
        // The ratio is the income period's, whatever month is shown; the
        // sample has no Budget kinds to split by (D-75).
        if (server) const RatioCard(),
      ],
    );
  }
}
