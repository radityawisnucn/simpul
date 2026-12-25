import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/select_field.dart';
import '../../../core/design/simpul_field.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/domain/money.dart';
import '../../setup/domain/setup_draft.dart';
import '../../setup/presentation/amount_field.dart';
import '../../setup/presentation/wallet_card.dart';

/// Adds a Wallet after setup: where it is, what to call it, what it holds and
/// in which currency. Whether it takes Budgets comes with the institution.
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
  var _currency = 'IDR';
  Object? _request;

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }

  int? get _opening => parseMoney(_balance.text, _currency);

  bool get _ready =>
      _institution != null && _name.text.trim().isNotEmpty && _opening != null;

  void _setCurrency(String currency) {
    _balance.text = retyped(
      _balance.text,
      _currency,
      currency,
      AppLocalizations.of(context).localeName,
    );
    _currency = currency;
  }

  Future<void> _save() async {
    final i = _institution!;
    final name = _name.text.trim();
    final opening = _opening!;
    final currency = _currency;
    // Only money in the base currency takes Budgets (BR-11).
    final base = ref.read(moneyViewProvider).currency;
    _request = (i.code, name, opening, currency);
    final outcome = await post(
      _request!,
      null,
      (repo, key, _) => repo.createWallet(
        name: name,
        type: i.type.name.toUpperCase(),
        institutionCode: i.code,
        institutionName: i.name,
        currency: currency,
        budgeted: i.budgeted && currency == base,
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
      backIcon: Icons.close,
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
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            SelectField<Institution>(
              id: SemanticsIds.walletFormInstitutionButton,
              label: l10n.walletFormInstitution,
              hint: l10n.walletFormPick,
              selected: _institution,
              onSelected: (i) => setState(() {
                _institution = i;
                _setCurrency(i.currency);
              }),
              options: [
                for (final i in institutions)
                  (
                    value: i,
                    id: '${SemanticsIds.walletInstitutionItem}.${i.code}',
                    label: i.name,
                    leading: SizedBox(width: 40, child: WalletSwatch(i)),
                  ),
              ],
            ),
            Semantics(
              identifier: SemanticsIds.walletFormNameInput,
              child: SimpulField(
                label: l10n.fieldName,
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                formatters: [LengthLimitingTextInputFormatter(maxNameLength)],
                onChanged: (_) => setState(() {}),
              ),
            ),
            SelectField<String>(
              id: SemanticsIds.walletFormCurrencyButton,
              label: l10n.walletCurrency,
              selected: _currency,
              onSelected: (c) => setState(() => _setCurrency(c)),
              options: [
                for (final (code, name) in [
                  ('IDR', l10n.currencyIdr),
                  ('USD', l10n.currencyUsd),
                ])
                  (
                    value: code,
                    id: '${SemanticsIds.walletFormCurrencyItem}.$code',
                    label: name,
                    leading: null,
                  ),
              ],
            ),
            Semantics(
              identifier: SemanticsIds.walletFormBalanceInput,
              child: MoneyField(
                label: l10n.walletBalance,
                controller: _balance,
                currency: _currency,
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        ?(_request == null ? null : failureText(_request!)),
      ],
    );
  }
}
