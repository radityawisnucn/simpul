import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/choice_row.dart';
import '../../../core/design/pair_switch.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/institutions.dart';
import '../domain/money.dart';
import '../domain/setup_draft.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../wallet/presentation/card_edit_sheet.dart';
import 'amount_field.dart';
import 'card_art.dart';
import 'setup_controller.dart';
import 'wallet_card.dart';

/// Shown first in the picker (mockup O03b).
const _popular = ['bca', 'mandiri', 'bri', 'bni', 'jago', 'gopay'];

String _typeLabel(AppLocalizations l10n, WalletType type) => switch (type) {
  WalletType.bank => l10n.walletTypeBank,
  WalletType.ewallet => l10n.walletTypeEwallet,
  WalletType.cash => l10n.walletTypeCash,
};

Future<T?> showSetupSheet<T>(BuildContext context, Widget child) =>
    showSimpulSheet<T>(context, (_) => child);

/// O03b: the chosen institution, or null when closed.
Future<Institution?> showInstitutionSheet(BuildContext context) =>
    showSetupSheet(context, const _InstitutionSheet());

/// O03c: adds a Wallet, or edits [wallet]. True when the user went back.
/// [toServer]: setup is long done, so it is created at once (ADR-0044).
Future<bool?> showWalletSheet(
  BuildContext context, {
  required Institution institution,
  SetupWallet? wallet,
  bool toServer = false,
}) => showSetupSheet(
  context,
  _WalletSheet(institution: institution, wallet: wallet, toServer: toServer),
);

/// Header and scrolling content that stays above the keyboard.
class SetupSheet extends StatelessWidget {
  const SetupSheet({
    super.key,
    required this.title,
    required this.leading,
    required this.children,
    this.onSave,
    this.saveId,
  });

  final String title;
  final Widget leading;
  final List<Widget> children;

  /// The tick at the top right; without it the sheet has a button of its own.
  final VoidCallback? onSave;
  final String? saveId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          // The short forms are all as high, whatever they ask for.
          constraints: BoxConstraints(
            minHeight: onSave == null
                ? 0
                : (MediaQuery.sizeOf(context).height * 0.62 - keyboard).clamp(
                    0,
                    double.infinity,
                  ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    leading,
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                    ),
                    if (onSave == null)
                      const SizedBox(width: 44)
                    else
                      ConfirmButton(
                        id: saveId!,
                        label: AppLocalizations.of(context).save,
                        onPressed: onSave,
                      ),
                  ],
                ),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SheetButton extends StatelessWidget {
  const SheetButton({
    super.key,
    required this.id,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final String id;
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      identifier: id,
      child: IconButton.filled(
        icon: Icon(icon),
        tooltip: tooltip,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(44),
          backgroundColor: colors.secondaryContainer,
          foregroundColor: colors.onSecondaryContainer,
        ),
        onPressed: onPressed,
      ),
    );
  }
}

class _InstitutionSheet extends StatefulWidget {
  const _InstitutionSheet();

  @override
  State<_InstitutionSheet> createState() => _InstitutionSheetState();
}

class _InstitutionSheetState extends State<_InstitutionSheet> {
  var _query = '';
  WalletType? _type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final query = _query.trim().toLowerCase();
    final matches = [
      for (final i in institutions)
        if ((_type == null || i.type == _type) &&
            i.name.toLowerCase().contains(query))
          i,
    ];
    final sections = _type == null && query.isEmpty
        ? [
            (l10n.walletPopular, _popular.map(institutionFor).toList()),
            (
              l10n.walletOthers,
              [
                for (final i in matches)
                  if (!_popular.contains(i.code)) i,
              ],
            ),
          ]
        : [(null, matches)];
    return SetupSheet(
      title: l10n.walletPickTitle,
      leading: SheetButton(
        id: SemanticsIds.setupSheetCloseButton,
        icon: Icons.close,
        tooltip: l10n.close,
        onPressed: () => Navigator.pop(context),
      ),
      children: [
        Semantics(
          identifier: SemanticsIds.setupInstitutionSearchInput,
          child: TextField(
            onChanged: (value) => setState(() => _query = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l10n.walletSearch,
            ),
          ),
        ),
        ChoiceRow<WalletType?>(
          idPrefix: SemanticsIds.setupInstitutionFilterItem,
          options: [
            (null, 'all', l10n.walletFilterAll),
            for (final t in WalletType.values) (t, t.name, _typeLabel(l10n, t)),
          ],
          selected: _type,
          onSelected: (t) => setState(() => _type = t),
        ),
        if (matches.isEmpty) Text(l10n.walletNoMatch),
        for (final (label, items) in sections) ...[
          if (label != null)
            Text(
              label,
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          LayoutBuilder(
            builder: (context, box) => Wrap(
              spacing: 12,
              runSpacing: 14,
              children: [
                for (final i in items)
                  SizedBox(
                    width: (box.maxWidth - 12) / 2,
                    child: _InstitutionTile(i),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _InstitutionTile extends StatelessWidget {
  const _InstitutionTile(this.institution);

  final Institution institution;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: '${SemanticsIds.setupInstitutionItem}.${institution.code}',
      button: true,
      label: institution.name,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.pop(context, institution),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              LayoutBuilder(
                builder: (context, box) =>
                    WalletSwatch(institution, width: box.maxWidth),
              ),
              Text(
                institution.name,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An input that assistive technology reads as one labelled field.
class SetupInput extends StatelessWidget {
  const SetupInput({
    super.key,
    required this.id,
    required this.label,
    required this.field,
    this.showLabel = true,
  });

  final String id;
  final String label;
  final Widget field;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        if (showLabel)
          ExcludeSemantics(
            child: Text(
              label,
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        Semantics(
          identifier: id,
          child: MergeSemantics(
            child: Semantics(label: label, child: field),
          ),
        ),
      ],
    );
  }
}

class _WalletSheet extends ConsumerStatefulWidget {
  const _WalletSheet({
    required this.institution,
    this.wallet,
    this.toServer = false,
  });

  final bool toServer;

  final Institution institution;
  final SetupWallet? wallet;

  @override
  ConsumerState<_WalletSheet> createState() => _WalletSheetState();
}

class _WalletSheetState extends ConsumerState<_WalletSheet>
    with JournalAttempt<_WalletSheet> {
  Object? _request;

  late var _type = widget.wallet?.type ?? widget.institution.type;
  late var _currency = widget.wallet?.currency ?? widget.institution.currency;
  late var _design = widget.wallet?.design;

  /// The wish; a foreign currency overrides it without forgetting it (BR-11).
  late var _budgeted = widget.wallet?.budgeted ?? widget.institution.budgeted;
  final _name = TextEditingController();
  final _balance = TextEditingController();
  String? _nameError;
  String? _balanceError;
  var _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    final l10n = AppLocalizations.of(context);
    final wallet = widget.wallet;
    _name.text = wallet?.name ?? l10n.walletDefaultName;
    if (wallet != null && wallet.balanceMinor > 0) {
      _balance.text = amountText(
        wallet.balanceMinor,
        wallet.currency,
        l10n.localeName,
      );
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }

  void _setCurrency(String currency) {
    _balance.text = retyped(
      _balance.text,
      _currency,
      currency,
      AppLocalizations.of(context).localeName,
    );
    setState(() {
      _currency = currency;
      _balanceError = null;
    });
  }

  Future<void> _pickSkin(String title) async {
    final look = await showCardEditSheet(
      context,
      skin: widget.institution,
      title: title,
      design: _design,
    );
    if (look == null || !mounted) return;
    setState(() => _design = look.design.isEmpty ? null : look.design);
  }

  Future<void> _create(
    String code,
    String institutionName,
    String name,
    int balance,
  ) async {
    // Only money in the base currency takes Budgets (BR-11).
    final budgeted =
        _budgeted && _currency == ref.read(moneyViewProvider).currency;
    final (type, currency, design) = (_type, _currency, _design);
    final request = (code, name, balance, type, currency, budgeted, design);
    setState(() => _request = request);
    final done = await post(
      request,
      null,
      (repo, key, _) => repo.createWallet(
        name: name,
        type: type.name.toUpperCase(),
        institutionCode: code,
        institutionName: institutionName,
        currency: currency,
        budgeted: budgeted,
        openingMinor: balance,
        design: design,
        idempotencyKey: key,
      ),
    );
    if (done != null && mounted) Navigator.pop(context);
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final draft = ref.read(setupControllerProvider);
    final controller = ref.read(setupControllerProvider.notifier);
    final old = widget.wallet;
    final code = old?.institutionCode ?? widget.institution.code;
    final institutionName = old?.institutionName ?? widget.institution.name;
    final name = _name.text.trim();
    final balance = parseMoney(_balance.text, _currency);
    final taken = widget.toServer
        ? ref
              .read(moneyViewProvider)
              .wallets
              .any(
                (w) =>
                    w.institutionCode == code &&
                    w.name.toLowerCase() == name.toLowerCase(),
              )
        : draft.wallets.any(
            (w) =>
                w.id != old?.id &&
                w.institutionCode == code &&
                w.name.toLowerCase() == name.toLowerCase(),
          );
    setState(() {
      _nameError = name.isEmpty
          ? l10n.fieldRequired
          : taken
          ? l10n.walletNameTaken(institutionName)
          : null;
      _balanceError = balance == null
          ? l10n.walletBalanceMax(
              exactMoney(maxAmountMinor, _currency, l10n.localeName),
            )
          : null;
    });
    if (_nameError != null || balance == null) return;
    if (widget.toServer) {
      _create(code, institutionName, name, balance);
      return;
    }
    final wallet = SetupWallet(
      id: old?.id ?? controller.newId(),
      name: name,
      institutionCode: code,
      institutionName: institutionName,
      type: _type,
      currency: _currency,
      budgeted: _budgeted,
      balanceMinor: balance,
      design: _design,
      // Pocket amounts mean nothing in another currency.
      pockets: old != null && old.currency == _currency
          ? old.pockets
          : const [],
    );
    controller.apply((d) => d.saveWallet(wallet));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final base = widget.toServer
        ? ref.watch(moneyViewProvider.select((v) => v.currency))
        : ref.watch(
            setupControllerProvider.select(
              // As it will be with this Wallet in this currency.
              (d) =>
                  d.wallets.any(
                    (w) => w.id != widget.wallet?.id && w.currency != _currency,
                  )
                  ? d.pickedCurrency
                  : _currency,
            ),
          );
    final wallet = widget.wallet;
    final title = wallet?.institutionName ?? widget.institution.name;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final skins = designsOf(
      widget.institution.code,
      ref.watch(cardArtProvider).value ?? const [],
    ).isNotEmpty;
    final card = WalletCard(
      skin: widget.institution,
      title: title,
      design: _design,
    );

    Widget labelled(String label, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Text(label, style: muted),
        child,
      ],
    );

    return SetupSheet(
      title: title,
      leading: wallet == null
          ? SheetButton(
              id: SemanticsIds.setupSheetBackButton,
              icon: Icons.chevron_left,
              tooltip: l10n.back,
              onPressed: () => Navigator.pop(context, true),
            )
          : SheetButton(
              id: SemanticsIds.setupSheetCloseButton,
              icon: Icons.close,
              tooltip: l10n.close,
              onPressed: () => Navigator.pop(context),
            ),
      children: [
        Center(
          child: SizedBox(
            width: 300,
            // The button below says the same to assistive technology.
            child: skins
                ? GestureDetector(
                    excludeFromSemantics: true,
                    onTap: () => _pickSkin(title),
                    child: card,
                  )
                : card,
          ),
        ),
        if (skins)
          Center(
            child: Semantics(
              identifier: SemanticsIds.setupWalletSkinButton,
              child: TextButton.icon(
                icon: const Icon(Icons.style_outlined, size: 20),
                label: Text(l10n.cardSkinChange),
                onPressed: () => _pickSkin(title),
              ),
            ),
          ),
        ChoiceRow(
          idPrefix: SemanticsIds.setupWalletTypeItem,
          options: [
            for (final t in WalletType.values) (t, t.name, _typeLabel(l10n, t)),
          ],
          selected: _type,
          onSelected: (t) => setState(() => _type = t),
        ),
        SetupInput(
          id: SemanticsIds.setupWalletNameInput,
          label: l10n.fieldName,
          field: TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(maxNameLength)],
            onChanged: (_) => setState(() => _nameError = null),
            decoration: InputDecoration(
              errorText: _nameError,
              errorMaxLines: 3,
            ),
          ),
        ),
        SetupInput(
          id: SemanticsIds.setupWalletBalanceInput,
          label: l10n.walletBalance,
          field: AmountField(
            controller: _balance,
            currency: _currency,
            error: _balanceError,
            style: theme.textTheme.headlineSmall,
            onChanged: (_) => setState(() => _balanceError = null),
          ),
        ),
        labelled(
          l10n.walletCurrency,
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: PairSwitch(
              id: SemanticsIds.setupWalletCurrencyButton,
              label: l10n.walletCurrency,
              options: const (('IDR', 'IDR', 'IDR'), ('USD', 'USD', 'USD')),
              selected: _currency,
              onChanged: _setCurrency,
            ),
          ),
        ),
        Semantics(
          identifier: SemanticsIds.setupWalletBudgetedToggle,
          child: SwitchListTile(
            title: Text(l10n.walletBudgeted),
            subtitle: _currency == base
                ? null
                : Text(l10n.walletBudgetedOff(base)),
            value: _budgeted && _currency == base,
            onChanged: _currency == base
                ? (value) => setState(() => _budgeted = value)
                : null,
            tileColor: theme.colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        ?(_request == null ? null : failureText(_request!)),
        Semantics(
          identifier: SemanticsIds.setupWalletSaveButton,
          child: FilledButton(
            onPressed: sending ? null : _save,
            child: saveLabel(wallet == null ? l10n.walletsAdd : l10n.save),
          ),
        ),
        if (wallet != null)
          Semantics(
            identifier: SemanticsIds.setupWalletDeleteButton,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              onPressed: () {
                ref
                    .read(setupControllerProvider.notifier)
                    .apply((d) => d.removeWallet(wallet.id));
                Navigator.pop(context);
              },
              child: Text(l10n.walletDelete),
            ),
          ),
      ],
    );
  }
}
