import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/domain/money.dart';
import '../../setup/domain/setup_draft.dart';

/// Adds a Wallet after setup: where it is, what to call it, what it holds.
/// Currency and whether it takes Budgets come with the institution.
class WalletFormScreen extends ConsumerStatefulWidget {
  const WalletFormScreen({super.key});

  @override
  ConsumerState<WalletFormScreen> createState() => _WalletFormScreenState();
}

class _WalletFormScreenState extends ConsumerState<WalletFormScreen>
    with JournalAttempt<WalletFormScreen> {
  final _name = TextEditingController();
  final _balance = TextEditingController();
  Institution? _institution;
  Object? _request;

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }

  int? get _opening =>
      parseMoney(_balance.text, _institution?.currency ?? 'IDR');

  bool get _ready =>
      _institution != null && _name.text.trim().isNotEmpty && _opening != null;

  Future<void> _save() async {
    final i = _institution!;
    final name = _name.text.trim();
    final opening = _opening!;
    _request = (i.code, name, opening);
    final outcome = await post(
      _request!,
      null,
      (repo, key, _) => repo.createWallet(
        name: name,
        type: i.type.name.toUpperCase(),
        institutionCode: i.code,
        institutionName: i.name,
        currency: i.currency,
        budgeted: i.budgeted,
        openingMinor: opening,
        idempotencyKey: key,
      ),
    );
    if (outcome != null && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SimpulPage(
      compact: true,
      title: l10n.walletsAdd,
      backId: SemanticsIds.walletFormBackButton,
      onBack: () => context.pop(),
      actions: [
        Semantics(
          container: true,
          identifier: SemanticsIds.walletFormSaveButton,
          child: FilledButton(
            onPressed: _ready && !sending ? _save : null,
            child: saveLabel(l10n.save),
          ),
        ),
      ],
      children: [
        Text(
          l10n.walletFormInstitution,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final i in institutions)
              Semantics(
                identifier: '${SemanticsIds.walletInstitutionItem}.${i.code}',
                child: ChoiceChip(
                  label: Text(i.name),
                  selected: _institution == i,
                  onSelected: (_) => setState(() => _institution = i),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Semantics(
          identifier: SemanticsIds.walletFormNameInput,
          child: TextField(
            controller: _name,
            maxLength: maxNameLength,
            decoration: InputDecoration(labelText: l10n.fieldName),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Semantics(
          identifier: SemanticsIds.walletFormBalanceInput,
          child: TextField(
            controller: _balance,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.walletBalance),
            onChanged: (_) => setState(() {}),
          ),
        ),
        ?(_request == null ? null : failureText(_request!)),
      ],
    );
  }
}
