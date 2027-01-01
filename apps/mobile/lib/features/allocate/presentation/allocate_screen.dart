import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/message.dart';
import '../../../core/design/money_keys.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/journal.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../../record/presentation/entry_parts.dart' show WalletField;
import '../../record/presentation/journal_attempt.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/amount_field.dart';
import '../domain/allocation.dart';
import '../domain/allocation_form.dart';

/// What each Budget of an account lacks, for the "Needs" lines. Auto-disposed,
/// so coming back to the screen asks again.
final shortfallsProvider = FutureProvider.autoDispose
    .family<List<Shortfall>, String>(
      (ref, accountKey) =>
          ref.watch(moneyRepositoryProvider).shortfalls(accountKey),
      retry: (_, _) => null,
    );

String _keyOf(Account a) => a.pocket ?? a.walletId;

/// S36: split the Free Funds of one account into Budgets (FR-TRF-06).
class AllocateScreen extends ConsumerStatefulWidget {
  const AllocateScreen({super.key, this.accountKey});

  /// The Pocket id, or the Wallet id when it has no Pockets.
  final String? accountKey;

  @override
  ConsumerState<AllocateScreen> createState() => _AllocateScreenState();
}

class _AllocateScreenState extends ConsumerState<AllocateScreen>
    with JournalAttempt<AllocateScreen> {
  String? _picked;
  var _amounts = <String, int>{};
  var _invalid = <String>{};
  final _controllers = <String, TextEditingController>{};
  String? _notice;

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/home');

  Account? _account(MoneyView view) {
    final all = [
      for (final a in accountsOf(view))
        if (a.budgeted) a,
    ];
    if (all.isEmpty) return null;
    final wanted = _picked ?? widget.accountKey;
    return all.where((a) => _keyOf(a) == wanted).firstOrNull ??
        (all..sort((a, b) => b.freeFundsMinor.compareTo(a.freeFundsMinor)))
            .first;
  }

  TextEditingController _controller(String budget) =>
      _controllers.putIfAbsent(budget, TextEditingController.new);

  void _apply(Account a, Map<String, int> next, {String? notice}) {
    final locale = AppLocalizations.of(context).localeName;
    setState(() {
      _amounts = next;
      _invalid = {};
      _notice = notice;
      for (final b in a.budgets) {
        final amount = next[b.key];
        _controller(b.key).text = amount == null
            ? ''
            : amountText(amount, a.currency, locale);
      }
    });
  }

  void _pick(Account picked, Account now) {
    if (_keyOf(picked) == _keyOf(now)) return;
    for (final c in _controllers.values) {
      c.clear();
    }
    setState(() {
      _picked = _keyOf(picked);
      _amounts = {};
      _invalid = {};
      _notice = null;
    });
  }

  Future<void> _repeat(Account a, AppLocalizations l10n) async {
    try {
      final last = await ref
          .read(moneyRepositoryProvider)
          .lastAllocation(_keyOf(a));
      if (!mounted) return;
      final known = {for (final b in a.budgets) b.key};
      final usable = [
        for (final l in last)
          if (known.contains(l.budgetId)) l,
      ];
      if (usable.isEmpty) {
        setState(() => _notice = l10n.allocateLastNone);
        return;
      }
      _apply(a, AllocationForm(freeMinor: 0).replace(usable).amounts);
    } catch (_) {
      if (mounted) setState(() => _notice = l10n.allocateLoadFailed);
    }
  }

  Future<void> _fill(Account a, AppLocalizations l10n) async {
    try {
      final items = await ref.refresh(shortfallsProvider(_keyOf(a)).future);
      if (!mounted) return;
      final known = {for (final b in a.budgets) b.key};
      final usable = [
        for (final s in items)
          if (known.contains(s.budgetId))
            BudgetShare(budgetId: s.budgetId, amountMinor: s.suggestedMinor),
      ];
      if (usable.isEmpty) {
        setState(() => _notice = l10n.allocateFillNone);
        return;
      }
      _apply(a, AllocationForm(freeMinor: 0).replace(usable).amounts);
    } catch (_) {
      if (mounted) setState(() => _notice = l10n.allocateLoadFailed);
    }
  }

  Future<void> _save(
    Account a,
    AllocationForm form,
    String money, {
    required bool server,
  }) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final accountId = _keyOf(a);
    final lines = form.lines;
    final request = form.requestKey(accountId);
    if (server) {
      final outcome = await post(
        request,
        null,
        (repo, key, at) => repo.allocate(
          accountId: accountId,
          lines: lines,
          idempotencyKey: key,
          occurredAt: at,
        ),
      );
      if (outcome == null) return;
    } else {
      // The sample and a draft keep their money in memory: one move of Free
      // Funds into the Budget per line.
      final names = {for (final b in a.budgets) b.key: b.name};
      for (final l in lines) {
        ref
            .read(journalProvider.notifier)
            .add(
              Entry(
                from: (walletId: a.walletId, pocket: a.pocket, budget: null),
                to: (
                  walletId: a.walletId,
                  pocket: a.pocket,
                  budget: l.budgetId,
                ),
                amountMinor: l.amountMinor,
                title: l10n.transferTitle(l10n.freeFunds, names[l.budgetId]!),
                detail: l10n.transferNotSpent,
              ),
            );
      }
    }
    if (mounted) _close();
    showMessage(messenger, l10n.allocateSaved(money, lines.length));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final server = serverMode;
    final account = _account(view);

    Widget page(List<Widget> body, [Widget? footer]) => Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: SimpulPage.maxWidth),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: Row(
                    children: [
                      Semantics(
                        container: true,
                        identifier: SemanticsIds.allocateBackButton,
                        child: IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).closeButtonTooltip,
                          onPressed: _close,
                        ),
                      ),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            l10n.allocateTitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: body,
                  ),
                ),
                ?footer,
              ],
            ),
          ),
        ),
      ),
    );

    if (account == null) {
      return page([Center(child: Text(l10n.allocateNoAccounts))]);
    }

    final key = _keyOf(account);
    String money(int minor) =>
        exactMoney(minor, account.currency, l10n.localeName);
    // A reload can drop a Budget: its line goes with it.
    final known = {for (final b in account.budgets) b.key};
    final form = AllocationForm(
      freeMinor: account.freeFundsMinor,
      amounts: {
        for (final e in _amounts.entries)
          if (known.contains(e.key)) e.key: e.value,
      },
      invalid: _invalid.intersection(known),
    );
    final suggestions = {
      for (final s
          in (server ? ref.watch(shortfallsProvider(key)).value : null) ??
              const <Shortfall>[])
        s.budgetId: s,
    };
    final formError = switch (form.error) {
      AllocationError.invalid => l10n.allocateErrorInvalid,
      AllocationError.over => l10n.allocateErrorOver(money(-form.leftMinor)),
      AllocationError.tooMany => l10n.allocateErrorTooMany,
      null => null,
    };
    final failure = failureText(
      form.requestKey(key),
      fundsText: l10n.allocateErrorFunds,
    );

    return page(
      [
        WalletField(
          id: SemanticsIds.allocateAccountButton,
          label: l10n.navWallet,
          view: view,
          selected: account,
          options: accountOptions(l10n, view, budgetedOnly: true),
          onSelected: (a) => _pick(a, account),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            l10n.freeFundsAmount(
              formatMoney(
                account.freeFundsMinor,
                account.currency,
                l10n.localeName,
              ),
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ),
        if (account.freeFundsMinor == 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.allocateNoFreeFunds,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ),
        if (server) ...[
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              Semantics(
                container: true,
                identifier: SemanticsIds.allocateRepeatButton,
                child: OutlinedButton(
                  onPressed: () => _repeat(account, l10n),
                  child: Text(l10n.allocateRepeat),
                ),
              ),
              Semantics(
                container: true,
                identifier: SemanticsIds.allocateFillButton,
                child: OutlinedButton(
                  onPressed: () => _fill(account, l10n),
                  child: Text(l10n.allocateFill),
                ),
              ),
            ],
          ),
        ],
        if (_notice != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              identifier: SemanticsIds.allocateNoticeText,
              liveRegion: true,
              child: Text(
                _notice!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ),
          ),
        const SizedBox(height: 16),
        RowCard(
          children: [
            for (final b in account.budgets)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.name, style: theme.textTheme.titleSmall),
                          if (suggestions[b.key] case final s?)
                            Text(
                              s.basis == ShortfallBasis.target
                                  ? l10n.allocateTarget(money(s.suggestedMinor))
                                  : l10n.allocateNeed(money(s.suggestedMinor)),
                              style: theme.textTheme.bodySmall!.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 156,
                      child: MergeSemantics(
                        child: Semantics(
                          identifier:
                              '${SemanticsIds.allocateRowInput}.${b.key}',
                          label: b.name,
                          child: MoneyTextField(
                            controller: _controller(b.key),
                            textAlign: TextAlign.end,
                            style: theme.textTheme.titleMedium,
                            digits: moneyDigits(
                              account.currency,
                              l10n.localeName,
                            ),
                            decoration: InputDecoration(
                              hintText: '0',
                              prefixText: moneySymbol(
                                account.currency,
                                l10n.localeName,
                              ),
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              isDense: true,
                            ),
                            onChanged: (text) {
                              final parsed = parseMoney(text, account.currency);
                              final next = parsed == null
                                  ? form.markInvalid(b.key)
                                  : form.set(b.key, parsed);
                              setState(() {
                                _amounts = next.amounts;
                                _invalid = next.invalid;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text(
                    l10n.allocateLeft,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                Semantics(
                  identifier: SemanticsIds.allocateLeftText,
                  liveRegion: true,
                  child: Text(
                    money(form.leftMinor),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            _Ribbon(form: form),
            if (formError != null)
              Semantics(
                identifier: SemanticsIds.allocateErrorText,
                liveRegion: true,
                child: Text(
                  formError,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ?failure,
            Semantics(
              container: true,
              identifier: SemanticsIds.allocateSaveButton,
              child: FilledButton(
                onPressed: !form.canSave || sending
                    ? null
                    : () => _save(
                        account,
                        form,
                        money(form.totalMinor),
                        server: server,
                      ),
                child: saveLabel(l10n.allocateSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// How the Free Funds splits: one segment per filled Budget, the rest plain.
class _Ribbon extends StatelessWidget {
  const _Ribbon({required this.form});

  final AllocationForm form;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = [
      cs.primary,
      cs.tertiary,
      cs.secondary,
      cs.primaryContainer,
      cs.tertiaryContainer,
    ];
    // Only layout widths are computed here, never money.
    final whole = form.freeMinor <= 0
        ? 1
        : (form.totalMinor > form.freeMinor ? form.totalMinor : form.freeMinor);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          height: 8,
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                for (final (i, a) in form.amounts.values.indexed)
                  SizedBox(
                    width: box.maxWidth * a / whole,
                    child: ColoredBox(color: colors[i % colors.length]),
                  ),
                Expanded(child: ColoredBox(color: cs.surfaceContainerHighest)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
