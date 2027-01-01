import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/message.dart';
import '../../../core/design/notched_card.dart';
import '../../../core/design/pair_switch.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/institutions.dart';
import '../domain/money.dart';
import '../domain/setup_draft.dart';
import '../domain/setup_path.dart';
import 'setup_controller.dart';
import 'setup_step.dart';
import 'wallet_card.dart';
import 'wallet_sheets.dart';

/// The Wallet step, opened from the review: both ways out lead back there.
const walletsFromReview = '/setup/wallets?from=review';

/// O03: the Wallets the user holds (FR-ONB-04, 05).
class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  /// The details at once; "back" in them leads to the institutions.
  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    Institution institution,
  ) async {
    final again = await showWalletSheet(context, institution: institution);
    if ((again ?? false) && context.mounted) await _add(context, ref);
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    if (ref.read(setupControllerProvider).accountCount >= maxAccounts) {
      showMessage(
        ScaffoldMessenger.of(context),
        l10n.walletsLimit(maxAccounts),
        tone: MessageTone.info,
      );
      return;
    }
    // "Back" in the details returns to the institutions.
    var again = true;
    while (again) {
      if (!context.mounted) return;
      final institution = await showInstitutionSheet(context);
      if (institution == null || !context.mounted) return;
      again = await showWalletSheet(context, institution: institution) ?? false;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final draft = ref.watch(setupControllerProvider);
    final wallets = draft.wallets;
    final fromReview =
        GoRouterState.of(context).uri.queryParameters['from'] == 'review';
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    String money(int minor, String currency) =>
        exactMoney(minor, currency, l10n.localeName);

    return SetupStep(
      step: stepCount('/setup/wallets', draft.picks),
      title: l10n.walletsTitle,
      subtitle: wallets.isEmpty ? l10n.walletsSubtitle : null,
      backId: SemanticsIds.setupBackButton,
      onBack: () => context.go(fromReview ? '/setup/review' : '/setup/choose'),
      actions: [
        wallets.isEmpty
            ? Semantics(
                identifier: SemanticsIds.setupWalletAddButton,
                child: FilledButton(
                  onPressed: () => _add(context, ref),
                  child: Text(l10n.walletsFind),
                ),
              )
            : Semantics(
                identifier: SemanticsIds.setupNextButton,
                child: FilledButton(
                  onPressed: () => context.go(
                    fromReview ? '/setup/review' : '/setup/pockets',
                  ),
                  child: Text(l10n.next),
                ),
              ),
      ],
      children: wallets.isEmpty
          ? [
              for (final code in const ['bca', 'mandiri', 'gopay', 'cash'])
                _Quick(
                  institution: institutionFor(code),
                  onTap: () => _open(context, ref, institutionFor(code)),
                ),
            ]
          : [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 8,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.walletsTotal, style: muted),
                      for (final currency in {
                        for (final w in wallets) w.currency,
                      })
                        Semantics(
                          identifier:
                              '${SemanticsIds.setupWalletTotalText}.$currency',
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              money(draft.totalMinor(currency), currency),
                              style: theme.textTheme.headlineSmall,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Text(l10n.walletsCount(wallets.length), style: muted),
                ],
              ),
              const SizedBox(height: 16),
              if (draft.currencies.length > 1) ...[
                _BudgetCurrency(draft: draft),
                const SizedBox(height: 16),
              ],
              WalletStack(
                cards: [
                  for (final wallet in wallets)
                    (
                      id: '${SemanticsIds.setupWalletCardItem}.${wallet.id}',
                      skin: institutionFor(wallet.institutionCode),
                      title: wallet.institutionName,
                      name: wallet.name,
                      balance: money(wallet.balanceMinor, wallet.currency),
                      detail: null,
                      design: wallet.design,
                      color: null,
                      mark: null,
                      onTap: () => showWalletSheet(
                        context,
                        institution: institutionFor(wallet.institutionCode),
                        wallet: wallet,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              DashedButton(
                id: SemanticsIds.setupWalletMoreButton,
                label: l10n.walletsAddMore,
                height: 52,
                onPressed: () => _add(context, ref),
              ),
            ],
    );
  }
}

/// Asked only of somebody with rupiah and dollars: Budgets use one currency.
class _BudgetCurrency extends ConsumerWidget {
  const _BudgetCurrency({required this.draft});

  final SetupDraft draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final other = draft.currency == 'IDR' ? 'USD' : 'IDR';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(l10n.setupCurrency, style: theme.textTheme.titleSmall),
                  Text(
                    l10n.setupCurrencyHint(other),
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            PairSwitch(
              id: SemanticsIds.setupCurrencyButton,
              label: l10n.setupCurrency,
              options: const (('IDR', 'IDR', 'IDR'), ('USD', 'USD', 'USD')),
              selected: draft.currency,
              onChanged: (c) => ref
                  .read(setupControllerProvider.notifier)
                  .apply((d) => d.withBaseCurrency(c)),
            ),
          ],
        ),
      ),
    );
  }
}

/// One of the common Wallets, a tap away from its details.
class _Quick extends StatelessWidget {
  const _Quick({required this.institution, required this.onTap});

  final Institution institution;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MergeSemantics(
        child: Semantics(
          identifier:
              '${SemanticsIds.setupWalletQuickItem}.${institution.code}',
          button: true,
          child: Material(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      WalletSwatch(institution),
                      Expanded(
                        child: Text(
                          institution.name,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Icon(
                        Icons.add,
                        size: 20,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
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

class DashedButton extends StatelessWidget {
  const DashedButton({
    super.key,
    required this.id,
    required this.label,
    required this.height,
    required this.onPressed,
  });

  final String id;
  final String label;
  final double height;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: id,
      child: CustomPaint(
        painter: DashedPainter(Theme.of(context).colorScheme.outline),
        child: TextButton(
          style: TextButton.styleFrom(
            minimumSize: Size.fromHeight(height),
            padding: const EdgeInsets.all(12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          onPressed: onPressed,
          child: Flex(
            direction: height > 100 ? Axis.vertical : Axis.horizontal,
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Icon(Icons.add, size: height > 100 ? 32 : 20),
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          ),
        ),
      ),
    );
  }
}
