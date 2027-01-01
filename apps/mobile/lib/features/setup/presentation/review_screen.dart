import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api_error.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../auth/presentation/session_controller.dart';
import '../data/onboarding_repository.dart';
import '../domain/institutions.dart';
import '../domain/money.dart';
import '../domain/setup_draft.dart';
import '../domain/setup_path.dart';
import 'list_steps.dart' show assetWorth;
import 'setup_controller.dart';
import 'setup_extras.dart';
import 'setup_step.dart';
import 'wallet_card.dart';
import 'wallets_screen.dart' show walletsFromReview;

/// O06: the whole structure before saving it (FR-ONB-13).
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  bool _sending = false;

  /// The user has just said how to keep it: Home is next, not another page.
  var _keeping = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    // Just signed in to keep the draft: send it without another tap.
    _keeping = ref.read(setupControllerProvider.notifier).takeKeeping();
    if (_keeping && ref.read(sessionControllerProvider).value != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _save();
      });
    }
  }

  Future<void> _save() async {
    if (_sending) return;
    final draft = ref.read(setupControllerProvider);
    final controller = ref.read(setupControllerProvider.notifier);
    final attempt = controller.attempt(
      Localizations.localeOf(context).languageCode,
    );
    setState(() {
      _sending = true;
      _error = null;
    });
    var accounts = const <String, String>{};
    // Read now: the screen can be left while it is sending.
    final extras = ref.read(setupExtrasProvider.notifier);
    try {
      accounts = await ref
          .read(onboardingRepositoryProvider)
          .complete(
            draft,
            locale: attempt.locale,
            idempotencyKey: attempt.key,
            now: attempt.now,
          );
    } catch (e) {
      // Whatever it was, the button must come back. The server already
      // having this setup is the same outcome as a success.
      if (problemCode(e) != 'ONBOARDING_ALREADY_COMPLETED') {
        if (mounted) {
          setState(() {
            _sending = false;
            _error = e;
          });
        }
        return;
      }
    }
    await extras.send(draft, accounts);
    if (!mounted) return;
    if (_keeping && ref.read(setupExtrasProvider).unsaved == 0) {
      return ref.read(sessionControllerProvider.notifier).setupFinished();
    }
    context.go('/setup/done');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final draft = ref.watch(setupControllerProvider);
    final signedIn = ref.watch(sessionControllerProvider).value != null;
    final code = _error == null ? null : problemCode(_error!);
    // Only an edit fixes these, so the button stays "Save and start".
    final failed =
        _error != null &&
        code != 'LIMIT_REACHED' &&
        code != 'INSUFFICIENT_FUNDS' &&
        code != 'NAME_TAKEN';
    final errorText = _error == null
        ? null
        : switch (code) {
            'LIMIT_REACHED' => l10n.reviewErrorLimit,
            'INSUFFICIENT_FUNDS' => l10n.reviewErrorFunds,
            'NAME_TAKEN' => l10n.reviewErrorName,
            'VALIDATION_FAILED' => l10n.reviewErrorInvalid,
            _ => rateLimitMessage(l10n, _error) ?? l10n.errorGeneric,
          };
    final muted = text.bodySmall!.copyWith(color: colors.onSurfaceVariant);
    final small = text.labelMedium!;

    /// Budgets and Free Funds of one leaf; tracking wallets have neither.
    List<Widget> under(SetupLeaf leaf, int depth) {
      if (!draft.isBudgeted(leaf.wallet)) return const [];
      String money(int minor) =>
          exactMoney(minor, leaf.wallet.currency, l10n.localeName);
      return [
        for (final b in draft.activeBudgets)
          if (b.leafId == leaf.id)
            _Line(
              label: b.name,
              amount: money(b.amountMinor),
              depth: depth,
              style: muted,
              amountStyle: small,
            ),
        _Line(
          label: l10n.freeFunds,
          amount: money(draft.freeFunds(leaf.id)),
          depth: depth,
          style: muted,
          amountStyle: small,
        ),
      ];
    }

    List<Widget> walletLines(SetupWallet w) {
      String money(int minor) => exactMoney(minor, w.currency, l10n.localeName);
      final leaves = draft.leaves.where((l) => l.wallet.id == w.id);
      return [
        _Line(
          leading: WalletSwatch(
            institutionFor(w.institutionCode),
            design: w.design,
          ),
          label: '${w.institutionName} · ${w.name}',
          note: w.pockets.isEmpty ? l10n.reviewNoPocket : null,
          amount: money(w.balanceMinor),
          style: text.titleMedium!,
        ),
        for (final leaf in leaves)
          if (leaf.pocket case final pocket?) ...[
            _Line(
              label: l10n.reviewPocket(pocket.name),
              amount: money(pocket.amountMinor),
              depth: 1,
              style: small,
            ),
            ...under(leaf, 2),
          ] else
            ...under(leaf, 1),
      ];
    }

    return SetupStep(
      step: stepCount('/setup/review', draft.picks),
      title: l10n.reviewTitle,
      backId: SemanticsIds.setupBackButton,
      onBack: () => context.go(stepBefore('/setup/review', draft.picks)),
      actions: [
        Semantics(
          identifier: !signedIn
              ? SemanticsIds.setupNextButton
              : failed
              ? SemanticsIds.setupReviewRetryButton
              : SemanticsIds.setupReviewSaveButton,
          child: FilledButton(
            onPressed: !signedIn
                ? () => context.go('/setup/keep')
                : _sending
                ? null
                : _save,
            child: _sending
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 10,
                    children: [
                      const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      Text(l10n.reviewSaving),
                    ],
                  )
                : Text(
                    !signedIn
                        ? l10n.next
                        : failed
                        ? l10n.reviewRetry
                        : l10n.reviewSave,
                  ),
          ),
        ),
        Semantics(
          identifier: SemanticsIds.setupReviewAddWalletButton,
          child: TextButton(
            onPressed: () => context.go(walletsFromReview),
            child: Text(l10n.walletsAddMore),
          ),
        ),
      ],
      children: [
        Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final currency in {
                  for (final w in draft.wallets) w.currency,
                }) ...[
                  _Line(
                    label: l10n.walletsTotal,
                    amount: exactMoney(
                      draft.totalMinor(currency),
                      currency,
                      l10n.localeName,
                    ),
                    style: text.titleMedium!,
                  ),
                  for (final w in draft.wallets)
                    if (w.currency == currency) ...walletLines(w),
                ],
              ],
            ),
          ),
        ),
        for (final (title, rows) in [
          (
            l10n.targetsTitle,
            [
              for (final g in draft.activeGoals)
                (
                  g.name,
                  null,
                  exactMoney(g.targetMinor, draft.currency, l10n.localeName),
                ),
            ],
          ),
          (
            l10n.setupPickBills,
            [
              for (final b in draft.activeBills)
                (
                  b.name,
                  l10n.setupBillDay(b.dueDay),
                  exactMoney(
                    b.amountMinor,
                    draft.leafOf(b)?.wallet.currency ?? draft.currency,
                    l10n.localeName,
                  ),
                ),
            ],
          ),
          (
            l10n.setupPickAssets,
            [
              for (final a in draft.activeAssets)
                (a.input.name, null, assetWorth(a.input, l10n.localeName)),
            ],
          ),
          (
            l10n.moreCards,
            [for (final c in draft.activeCards) (c.name, null, '')],
          ),
        ])
          if (rows.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Material(
                color: colors.surface,
                borderRadius: BorderRadius.circular(18),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(title, style: text.titleMedium),
                      for (final (name, note, amount) in rows)
                        _Line(
                          label: name,
                          note: note,
                          amount: amount,
                          style: small,
                        ),
                    ],
                  ),
                ),
              ),
            ),
        const SizedBox(height: 16),
        Text(l10n.reviewHint, style: muted),
        if (errorText != null) ...[
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Text(errorText, style: TextStyle(color: colors.error)),
          ),
        ],
      ],
    );
  }
}

/// One row of the tree; the amount drops to its own line when it does not fit.
class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.amount,
    required this.style,
    this.amountStyle,
    this.leading,
    this.note,
    this.depth = 0,
  });

  final String label;
  final String amount;
  final TextStyle style;
  final TextStyle? amountStyle;
  final Widget? leading;
  final String? note;
  final int depth;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: Container(
        margin: EdgeInsetsDirectional.only(start: depth * 16),
        padding: EdgeInsetsDirectional.fromSTEB(depth > 0 ? 10 : 0, 6, 0, 6),
        decoration: depth > 0
            ? BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(color: colors.outlineVariant, width: 2),
                ),
              )
            : null,
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  ?leading,
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: style),
                        if (note != null)
                          Text(
                            note!,
                            style: Theme.of(context).textTheme.bodySmall!
                                .copyWith(color: colors.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  amount,
                  // Amounts stay full ink even on muted rows.
                  style: amountStyle ?? style,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
