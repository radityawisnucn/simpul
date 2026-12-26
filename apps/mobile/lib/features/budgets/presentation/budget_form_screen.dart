import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api_error.dart';
import '../../../core/design/budget_icons.dart';
import '../../../core/design/choice_row.dart';
import '../../../core/design/simpul_field.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/amount_field.dart';
import '../../setup/domain/setup_draft.dart' show maxNameLength;

/// "Budget baru": a spending Budget with its limit (FR-ENV-02, ADR-0039).
/// Money goes in later, through Alokasikan, which the message offers.
class BudgetFormScreen extends ConsumerStatefulWidget {
  const BudgetFormScreen({super.key});

  @override
  ConsumerState<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends ConsumerState<BudgetFormScreen> {
  final _name = TextEditingController();
  final _limit = TextEditingController();
  var _kind = 'NEEDS';
  var _period = 'MONTHLY';
  String? _icon;
  String? _error;
  var _sending = false;

  /// A request that got no answer, so the server may have made the Budget.
  Object? _unsure;

  @override
  void dispose() {
    _name.dispose();
    _limit.dispose();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/budgets');

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final name = _name.text.trim();
    final limit = parseMoney(_limit.text, ref.read(moneyViewProvider).currency);
    final invalid = name.isEmpty || name.runes.length > maxNameLength
        ? l10n.budgetFormErrorName
        : limit == null || limit <= 0 || limit > maxAmountMinor
        ? l10n.budgetFormErrorLimit
        : null;
    if (invalid != null) {
      setState(() => _error = invalid);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    final request = (name, _kind, _period, limit, _icon);
    void done() {
      if (mounted) _close();
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.budgetCreated(name)),
          action: SnackBarAction(
            label: l10n.budgetFill,
            onPressed: () => router.push('/allocate'),
          ),
        ),
      );
    }

    try {
      await container
          .read(moneyRepositoryProvider)
          .createBudget(
            name: name,
            kind: _kind,
            period: _period,
            limitMinor: limit,
            icon: _icon,
          );
      done();
    } catch (e) {
      final code = problemCode(e);
      // The call has no Idempotency-Key: a name taken after an unanswered
      // try of this same request is the Budget it asked for.
      if (code == 'NAME_TAKEN' && request == _unsure) return done();
      if (e is DioException && e.response == null) _unsure = request;
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = switch (code) {
          'NAME_TAKEN' => l10n.budgetNameTaken,
          'LIMIT_REACHED' => l10n.budgetFormErrorFull,
          _ => rateLimitMessage(l10n, e) ?? l10n.errorGeneric,
        };
      });
    } finally {
      // Also after a failure, which may have committed.
      container.invalidate(serverMoneyProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    void edited() => setState(() => _error = null);

    return SimpulPage(
      compact: true,
      title: l10n.budgetsNew,
      backId: SemanticsIds.budgetFormBackButton,
      onBack: _close,
      actions: [
        if (_error != null)
          Semantics(
            identifier: SemanticsIds.budgetFormErrorText,
            liveRegion: true,
            child: Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        Semantics(
          identifier: SemanticsIds.budgetFormSaveButton,
          child: FilledButton(
            onPressed: _sending ? null : _save,
            child: Text(l10n.budgetFormSave),
          ),
        ),
      ],
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Semantics(
              identifier: SemanticsIds.budgetFormNameInput,
              child: SimpulField(
                label: l10n.budgetName,
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => edited(),
              ),
            ),
            BudgetIconPicker(
              idPrefix: SemanticsIds.budgetFormIconItem,
              selected: budgetIconKey(_icon, _name.text.trim()),
              onSelected: (icon) => setState(() => _icon = icon),
            ),
            Text(l10n.budgetKindTitle, style: theme.textTheme.bodySmall),
            ChoiceRow<String>(
              idPrefix: SemanticsIds.budgetFormKindItem,
              selected: _kind,
              onSelected: (kind) => setState(() => _kind = kind),
              options: [
                ('NEEDS', 'NEEDS', l10n.reportRatioNeeds),
                ('WANTS', 'WANTS', l10n.reportRatioWants),
              ],
            ),
            Semantics(
              identifier: SemanticsIds.budgetFormLimitInput,
              child: MoneyField(
                label: l10n.budgetLimit,
                controller: _limit,
                currency: ref.watch(
                  moneyViewProvider.select((v) => v.currency),
                ),
                onChanged: (_) => edited(),
              ),
            ),
            Text(l10n.budgetPeriodTitle, style: theme.textTheme.bodySmall),
            ChoiceRow<String>(
              idPrefix: SemanticsIds.budgetFormPeriodItem,
              selected: _period,
              onSelected: (period) => setState(() {
                _period = period;
                _error = null;
              }),
              options: [
                ('DAILY', 'DAILY', l10n.freqDaily),
                ('WEEKLY', 'WEEKLY', l10n.freqWeekly),
                ('MONTHLY', 'MONTHLY', l10n.freqMonthly),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
