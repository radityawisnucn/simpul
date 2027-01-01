import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:simpul_api/simpul_api.dart'
    show JournalDetail, JournalDetailTypeEnum, JournalPosting;

import '../../../core/design/loading.dart';
import '../../../core/design/motion.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../home/presentation/home_blocks.dart' show signedMoney;
import '../../money/data/money_repository.dart';
import '../../money_view/journal.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../../record/presentation/categories.dart';
import '../../record/presentation/entry_edit.dart';
import '../../record/presentation/entry_form.dart';
import '../../record/presentation/entry_parts.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../record/presentation/record_screen.dart';
import '../../record/presentation/transfer_screen.dart';
import '../../setup/domain/money.dart';

/// One journal with its correction links; loads again after a change.
final journalDetailProvider = FutureProvider.autoDispose
    .family<JournalDetail, String>(
      (ref, id) => ref.watch(moneyRepositoryProvider).journal(id),
      retry: (_, _) => null,
    );

/// One journal in one sheet (ADR-0050): locked to read, and unlocked by one
/// button into the form that records one, filled with it (FR-TXN-05 to 08).
class JournalDetailScreen extends ConsumerStatefulWidget {
  const JournalDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<JournalDetailScreen> createState() =>
      _JournalDetailScreenState();
}

class _JournalDetailScreenState extends ConsumerState<JournalDetailScreen>
    with
        JournalAttempt<JournalDetailScreen>,
        JournalEditing<JournalDetailScreen> {
  static const _changeable = {
    JournalDetailTypeEnum.INCOME,
    JournalDetailTypeEnum.EXPENSE,
    JournalDetailTypeEnum.ENVELOPE_TRANSFER,
    JournalDetailTypeEnum.ACCOUNT_TRANSFER,
  };

  final _note = TextEditingController();

  /// The form is on screen. It works on the journal as it was when unlocked.
  EntryEdit? _edit;

  /// Where the app cannot rebuild the journal (its Wallet is gone), only the
  /// note and the category unlock, in place.
  var _loose = false;
  String? _category;

  /// The categories are open under their row.
  var _picking = false;

  /// The question before a void is on screen.
  var _asking = false;

  /// What the last void sent, to show its failure.
  Object? _request;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _leave() => context.canPop() ? context.pop() : context.go('/activity');

  void _unlock(JournalDetail j, JournalEditSeed? seed) => setState(() {
    _asking = false;
    _request = null;
    editRequest = null;
    if (seed != null) {
      _edit = EntryEdit(
        j,
        seed,
        onDone: ({required saved}) => _lock(j, saved: saved),
      );
    } else {
      _loose = true;
      _picking = false;
      _note.text = j.note ?? '';
      _category = j.categoryId;
    }
  });

  Future<void> _lock(JournalDetail j, {required bool saved}) async {
    if (saved) {
      ref.invalidate(journalDetailProvider(j.id));
      try {
        await ref.read(journalDetailProvider(j.id).future);
      } on Object {
        // Saved all the same; the sheet offers to load it again.
      }
    }
    if (mounted) {
      setState(() {
        _edit = null;
        _loose = false;
      });
    }
  }

  Future<void> _void(JournalDetail j) async {
    _request = ('void', j.id);
    final outcome = await post(
      _request!,
      null,
      (repo, key, _) => repo.reverse(j.id, idempotencyKey: key),
    );
    if (!mounted) return;
    if (outcome != null) return _leave();
    setState(() => _asking = false);
    ref.invalidate(journalDetailProvider(j.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final detail = ref.watch(journalDetailProvider(widget.id));
    if (detail.value case final j?) {
      return SmoothSize(
        child: switch (_edit) {
          final edit? when edit.seed.from != null && edit.seed.to != null =>
            TransferScreen(edit: edit, onKind: (_) {}),
          final edit? => RecordScreen(
            kind: edit.seed.from == null ? EntryKind.income : EntryKind.expense,
            edit: edit,
            onKind: (_) {},
          ),
          null => _sheet(l10n, theme, j),
        },
      );
    }
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.journalBackButton,
        onClose: _leave,
        middle: Text(l10n.journalTitle, style: theme.textTheme.titleMedium),
      ),
      children: [
        if (detail.isLoading)
          Loading(
            onRetry: () => ref.invalidate(journalDetailProvider(widget.id)),
            child: const Column(
              spacing: entryGap,
              children: [SkeletonCard(), SkeletonRows(4, mark: false)],
            ),
          )
        else ...[
          Text(l10n.errorGeneric, textAlign: TextAlign.center),
          Semantics(
            identifier: SemanticsIds.journalRetryButton,
            child: TextButton(
              onPressed: () => ref.invalidate(journalDetailProvider(widget.id)),
              child: Text(l10n.moneyRetry),
            ),
          ),
        ],
      ],
    );
  }

  Widget _sheet(AppLocalizations l10n, ThemeData theme, JournalDetail j) {
    final view = ref.watch(moneyViewProvider);
    final seed = journalEditSeed(j, view);
    final (from, to) = (seed?.from, seed?.to);
    final currency = j.postings.first.currency.name;
    final open = j.reversedAt == null && _changeable.contains(j.type);
    final income = j.type == JournalDetailTypeEnum.INCOME;
    final budgetsOnly = j.type == JournalDetailTypeEnum.ENVELOPE_TRANSFER;
    final transfer = from != null && to != null;

    // The categories of its kind; none for a transfer, or while unknown.
    final user = ref.watch(serverUserProvider);
    final categories = [
      if (user != null && (income || j.type == JournalDetailTypeEnum.EXPENSE))
        for (final c
            in ref.watch(categoriesProvider(user)).value ??
                const <JournalCategory>[])
          if (c.income == income) c,
    ];
    final categoryId = _loose ? _category : j.categoryId;
    final category = categories.where((c) => c.id == categoryId).firstOrNull;

    List<Widget> side(
      Place p, {
      required String account,
      required String budget,
      bool withAccount = true,
      bool withBudget = true,
    }) {
      final a = accountsOf(
        view,
      ).firstWhere((a) => a.walletId == p.walletId && a.pocket == p.pocket);
      final held = budgetsOn(view, a).where((b) => b.key == p.budget);
      return [
        if (withAccount)
          EntryRow(
            id: SemanticsIds.addAccountButton,
            label: account,
            value: a.label,
          ),
        if (withBudget && a.budgeted)
          EntryRow(
            id: SemanticsIds.addBudgetButton,
            label: budget,
            value: held.firstOrNull?.name ?? l10n.freeFunds,
          ),
      ];
    }

    // As in the form that opens in its place, row for row.
    final rows = [
      if (_loose)
        NoteRow(controller: _note, enabled: !sending)
      else
        NoteRow(text: j.note),
      if (from != null)
        ...side(
          from,
          account: transfer && !budgetsOnly
              ? l10n.transferFrom
              : l10n.navWallet,
          budget: budgetsOnly ? l10n.transferFrom : l10n.billsBudget,
        ),
      if (to != null)
        ...side(
          to,
          account: transfer ? l10n.transferTo : l10n.navWallet,
          budget: budgetsOnly ? l10n.transferTo : l10n.billsBudget,
          // A Budget transfer stays in one Wallet; an income has no Budget.
          withAccount: !budgetsOnly,
          withBudget: transfer,
        ),
      if (seed == null)
        for (final p in j.postings)
          EntryRow(
            id: null,
            label: _placeName(l10n, view, p),
            value: signedMoney(p.amountMinor, p.currency.name, l10n.localeName),
          ),
      if (categories.isNotEmpty)
        EntryRow(
          id: SemanticsIds.addCategoryButton,
          label: l10n.cardsCategory,
          value: category == null
              ? l10n.billsNoChoice
              : categoryName(l10n, category.code),
          onTap: _loose && !sending
              ? () => setState(() => _picking = !_picking)
              : null,
          panel: _loose && _picking
              ? PickPanel<({String? id})>(
                  options: categoryOptions(l10n, [
                    // Of the one picked its parts too, to be more exact.
                    for (final c in categories)
                      if (!isPart(c.code) ||
                          wholeOf(c.code) ==
                              wholeOf(
                                categories
                                        .where((x) => x.id == _category)
                                        .firstOrNull
                                        ?.code ??
                                    '',
                              ))
                        c,
                  ], none: j.categoryId == null),
                  selected: (c) => c.id == _category,
                  onPick: (c) => setState(() {
                    _category = c.id;
                    _picking = false;
                  }),
                )
              : null,
        ),
      EntryRow(
        id: SemanticsIds.addDayButton,
        label: l10n.billsDate,
        value: DateFormat.yMMMMd(
          l10n.localeName,
        ).add_Hm().format(j.occurredAt.toLocal()),
      ),
    ];

    /// Only the note and the category: nothing else can have changed.
    void save() => saveEdit(
      EntryEdit(j, (
        from: null,
        to: null,
      ), onDone: ({required saved}) => _lock(j, saved: saved)),
      view: view,
      from: null,
      to: null,
      amount: j.postings.first.amountMinor.abs(),
      at: j.occurredAt.toLocal(),
      note: _note.text.trim(),
      category: _category == j.categoryId ? null : _category,
      cell: '',
    );

    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.journalBackButton,
        onClose: _leave,
        middle: Semantics(
          header: true,
          child: Text(
            journalTypeName(l10n, j.type),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ),
        confirmId: !open
            ? null
            : _loose
            ? SemanticsIds.addSaveButton
            : SemanticsIds.journalEditButton,
        confirmIcon: _loose ? Icons.check : Icons.edit_outlined,
        confirmQuiet: !_loose,
        confirmLabel: !_loose
            ? l10n.journalEdit
            : sending
            ? l10n.reviewSaving
            : l10n.save,
        busy: sending,
        onConfirm: sending
            ? null
            : _loose
            ? save
            : () => _unlock(j, seed),
      ),
      bottom: !open || _loose
          ? const SizedBox.shrink()
          : _VoidPart(
              asking: _asking,
              sending: sending,
              onAsk: (asking) => setState(() => _asking = asking),
              onVoid: () => _void(j),
            ),
      children: [
        EntryForm(
          amount: transfer
              ? formatMoney(
                  j.postings.first.amountMinor.abs(),
                  currency,
                  l10n.localeName,
                )
              : signedMoney(
                  j.postings.first.amountMinor,
                  currency,
                  l10n.localeName,
                ),
          warning: j.reversedAt == null
              ? null
              : j.amendedBy != null
              ? l10n.journalAmended
              : l10n.journalVoided,
          rows: rows,
        ),
        if (_loose ? editRequest : _request case final r?) ?failureText(r),
      ],
    );
  }

  /// A posting's Wallet or Pocket and its Budget, for a journal the sheet only
  /// shows.
  static String _placeName(
    AppLocalizations l10n,
    MoneyView view,
    JournalPosting p,
  ) {
    final account = accountsOf(
      view,
    ).where((a) => (a.pocket ?? a.walletId) == p.accountId).firstOrNull?.label;
    final budget = p.envelopeId == null
        ? null
        : p.envelopeId == view.freeFundsId
        ? l10n.freeFunds
        : view.budgets.where((b) => b.key == p.envelopeId).firstOrNull?.name;
    return [?account, ?budget].join(' · ');
  }
}

/// The way to void at the bottom of the sheet. The question takes the room
/// above it that was already there, and its answers the place of the button.
class _VoidPart extends StatelessWidget {
  const _VoidPart({
    required this.asking,
    required this.sending,
    required this.onAsk,
    required this.onVoid,
  });

  final bool asking;
  final bool sending;
  final ValueChanged<bool> onAsk;
  final VoidCallback onVoid;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Visibility(
          visible: asking,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Semantics(
            liveRegion: true,
            child: Text(
              l10n.journalVoidBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall!.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (!asking)
          Semantics(
            container: true,
            identifier: SemanticsIds.journalVoidButton,
            child: TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(88, 52),
                backgroundColor: colors.surface,
                foregroundColor: colors.error,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: sending ? null : () => onAsk(true),
              child: Text(l10n.journalVoid),
            ),
          )
        else
          Row(
            spacing: 8,
            children: [
              // On the left: a second tap by the same thumb lands on "keep".
              Expanded(
                child: Semantics(
                  container: true,
                  identifier: SemanticsIds.journalVoidConfirmButton,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.error,
                      foregroundColor: colors.onError,
                    ),
                    onPressed: sending ? null : onVoid,
                    child: Text(
                      l10n.journalVoidConfirm,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Semantics(
                  container: true,
                  identifier: SemanticsIds.journalVoidCancelButton,
                  child: OutlinedButton(
                    onPressed: sending ? null : () => onAsk(false),
                    child: Text(
                      l10n.journalVoidKeep,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
