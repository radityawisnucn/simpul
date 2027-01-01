import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../activity/presentation/day_groups.dart';
import '../../activity/presentation/session_transactions.dart';
import '../../activity/presentation/spending_chart.dart' show watchMoney;
import '../../home/presentation/home_blocks.dart';
import '../../money/data/money_mapper.dart' show activityOf;
import '../../money/data/money_repository.dart';
import '../../money_view/money_view_provider.dart';

/// As many as one page of the history may hold here; more reads "50+".
const _most = 50;

/// The newest expenses with [name] in their note, and whether there may be
/// more.
final _boughtProvider = FutureProvider.autoDispose
    .family<({List<ActivityRecord> rows, bool more}), String>((
      ref,
      name,
    ) async {
      watchMoney(ref);
      final page = await ref
          .watch(moneyRepositoryProvider)
          .accountHistory(null, type: 'EXPENSE', search: name, limit: _most);
      // The server searches Wallets, Budgets and categories too.
      final shop = name.toLowerCase();
      return (
        rows: [
          for (final r in activityOf(page.items, ref.watch(moneyViewProvider)))
            if (!r.voided && (r.note ?? '').toLowerCase().contains(shop)) r,
        ],
        more: page.nextCursor != null,
      );
    }, retry: (_, _) => null);

/// What was bought at the shop of a card: the last three, and how many
/// (ADR-0079). Nothing at all while that is not known.
class BoughtHere extends ConsumerWidget {
  const BoughtHere({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final found = ref.watch(_boughtProvider(name)).value;
    if (found == null || found.rows.isEmpty) return const SizedBox.shrink();
    final rows = sessionTransactions(found.rows, l10n);
    void all() => showSimpulSheet<void>(
      context,
      (context) => SheetBody(
        header: SheetHeader(
          closeId: SemanticsIds.cardDetailBoughtCloseButton,
          onClose: () => Navigator.pop(context),
          middle: Text(
            l10n.cardsBoughtAt(name),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ),
        children: [
          DayGroups(rows, currency: ref.read(moneyViewProvider).currency),
        ],
      ),
      tall: true,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.cardsBought,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
            Semantics(
              container: true,
              identifier: SemanticsIds.cardDetailBoughtButton,
              child: TextButton.icon(
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.chevron_right, size: 20),
                onPressed: all,
                label: Text(
                  found.more
                      ? l10n.cardsBoughtMore
                      : l10n.cardsBoughtCount(rows.length),
                ),
              ),
            ),
          ],
        ),
        TransactionCard(rows.take(3).toList()),
      ],
    );
  }
}
