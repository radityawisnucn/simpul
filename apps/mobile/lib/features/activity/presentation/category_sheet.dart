import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:simpul_api/simpul_api.dart' show JournalListItem;

import '../../../core/design/joined_group.dart' show AmountText;
import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money/data/money_mapper.dart' show activityOf;
import '../../money/data/money_repository.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/categories.dart';
import '../../report/presentation/trend_card.dart' show Month;
import '../../setup/domain/money.dart';
import 'day_groups.dart';
import 'session_transactions.dart';
import 'spending_chart.dart';

/// Spending without a category, as `spentOn` names it.
const _none = 'none';

/// A category's name; null is spending without one.
String categoryLabel(AppLocalizations l10n, String? code) =>
    code == null ? l10n.activityNoCategory : categoryName(l10n, code);

/// Every journal behind some categories of a month. The codes are one text,
/// commas between them: a list is no key.
final _spentOnProvider = FutureProvider.autoDispose
    .family<List<JournalListItem>, (Month, String?, String)>((ref, of) async {
      watchMoney(ref);
      final ((year, month), account, codes) = of;
      final repo = ref.watch(moneyRepositoryProvider);
      final items = <JournalListItem>[];
      String? cursor;
      do {
        final page = await repo.accountHistory(
          account,
          from: DateTime(year, month),
          to: DateTime(year, month + 1, 0),
          spentOn: codes.split(','),
          limit: 100,
          cursor: cursor,
        );
        items.addAll(page.items);
        cursor = page.nextCursor;
      } while (cursor != null);
      return items;
    }, retry: (_, _) => null);

/// The spending of a month under [codes], day by day (ADR-0043). The figure is
/// read from the report the chart draws, so the two agree.
class CategorySheet extends ConsumerWidget {
  const CategorySheet({
    super.key,
    required this.month,
    required this.account,
    required this.codes,
  });

  final Month month;

  /// A Wallet with its Pockets; null is all of them.
  final String? account;

  /// Null is spending without a category; several are the rest of the chart.
  final List<String?> codes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
    final view = ref.watch(moneyViewProvider);
    final report = ref.watch(categoryReportProvider((month, account))).value;
    final parts = [
      for (final i
          in report?.items ?? const <({String? code, int spentMinor})>[])
        if (codes.contains(i.code)) i,
    ];
    final currency = report?.currency ?? view.currency;
    String money(int minor) => formatMoney(minor, currency, l10n.localeName);

    final key = (month, account, codes.map((c) => c ?? _none).join(','));
    final async = ref.watch(_spentOnProvider(key));
    final items = async.value;
    final records = items == null ? null : activityOf(items, view);
    final wallet = view.wallets.where((w) => w.id == account).firstOrNull;

    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.categoryCloseButton,
        onClose: () => Navigator.pop(context),
        middle: Semantics(
          header: true,
          child: Text(
            codes.length == 1
                ? categoryLabel(l10n, codes.single)
                : l10n.activityOther,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ),
      ),
      children: [
        Semantics(
          identifier: SemanticsIds.categoryTotalText,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: AmountText(
              money(parts.fold(0, (sum, i) => sum + i.spentMinor)),
              style: theme.textTheme.headlineLarge!.copyWith(
                color: colors.onSurface,
              ),
            ),
          ),
        ),
        Text(
          l10n.categorySheetNote(
            DateFormat.yMMMM(
              l10n.localeName,
            ).format(DateTime(month.$1, month.$2)),
            wallet == null
                ? l10n.activityWalletAll
                : '${wallet.institutionName} · ${wallet.name}',
          ),
          textAlign: TextAlign.center,
          style: muted,
        ),
        const SizedBox(height: 16),
        if (codes.length > 1) ...[
          RowCard(
            children: [
              for (final i in parts)
                NavRow(
                  id: '${SemanticsIds.categoryPartItem}.${i.code ?? _none}',
                  label: categoryLabel(l10n, i.code),
                  value: money(i.spentMinor),
                  onTap: () => showSimpulSheet<void>(
                    context,
                    (_) => CategorySheet(
                      month: month,
                      account: account,
                      codes: [i.code],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (records == null)
          Center(
            child: async.isLoading
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  )
                : Column(
                    children: [
                      Text(l10n.homeTransactionsFailed),
                      Semantics(
                        identifier: SemanticsIds.categoryRetryButton,
                        child: TextButton(
                          onPressed: () =>
                              ref.invalidate(_spentOnProvider(key)),
                          child: Text(l10n.moneyRetry),
                        ),
                      ),
                    ],
                  ),
          )
        else ...[
          if (items!.isEmpty) Text(l10n.categoryNoRows, style: muted),
          DayGroups(sessionTransactions(records, l10n), currency: currency),
          if (records.length < items.length)
            Semantics(
              identifier: SemanticsIds.categoryHiddenText,
              child: Text(
                l10n.categoryHidden(items.length - records.length),
                style: muted,
              ),
            ),
        ],
      ],
    );
  }
}
