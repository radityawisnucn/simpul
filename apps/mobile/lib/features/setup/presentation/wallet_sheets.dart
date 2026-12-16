import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/design/choice_row.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/institutions.dart';
import '../domain/money.dart';
import '../domain/setup_draft.dart';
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
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      constraints: const BoxConstraints(maxWidth: SimpulPage.maxWidth),
      builder: (context) => child,
    );

/// O03b: the chosen institution, or null when closed.
Future<Institution?> showInstitutionSheet(BuildContext context) =>
    showSetupSheet(context, const _InstitutionSheet());

/// O03c: adds a Wallet, or edits [wallet]. True when the user went back.
Future<bool?> showWalletSheet(
  BuildContext context, {
  required Institution institution,
  SetupWallet? wallet,
}) => showSetupSheet(
  context,
  _WalletSheet(institution: institution, wallet: wallet),
);

/// Grab bar, header and scrolling content that stays above the keyboard.
class SetupSheet extends StatelessWidget {
  const SetupSheet({
    super.key,
    required this.title,
    required this.leading,
    required this.children,
  });

  final String title;
  final Widget leading;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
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
                  const SizedBox(width: 44),
                ],
              ),
              ...children,
            ],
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
              Container(
                height: 96,
                decoration: BoxDecoration(
                  color: Color(institution.color),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  institution.name.characters.first.toUpperCase(),
                  textScaler: TextScaler.noScaling,
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: institution.darkText ? Palet.tinta : Palet.putih,
                  ),
                ),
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

/// [minor] as it is typed, without the symbol.
String amountText(int minor, String currency, String locale) =>
    formatMoney(minor, currency, locale).replaceFirst(RegExp(r'^\D+'), '');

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

/// Money input: grouped digits, or free decimals for USD.
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    required this.currency,
    required this.onChanged,
    this.error,
    this.style,
  });

  final TextEditingController controller;
  final String currency;
  final ValueChanged<String> onChanged;
  final String? error;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context).localeName;
    final usd = currency == 'USD';
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: usd),
      inputFormatters: [
        usd
            ? FilteringTextInputFormatter.allow(RegExp('[0-9.,]'))
            : GroupedDigits(locale),
      ],
      style: style,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: '0',
        // Keeps the prefix visible while the field is empty.
        floatingLabelBehavior: FloatingLabelBehavior.always,
        // The symbol of the app's money format (BR-44).
        prefixText: formatMoney(
          0,
          currency,
          locale,
        ).replaceFirst(RegExp(r'\d.*'), ''),
        errorText: error,
        errorMaxLines: 3,
      ),
    );
  }
}

/// Digits grouped as typed (`3.250.000`), for currencies without cents.
class GroupedDigits extends TextInputFormatter {
  GroupedDigits(this.locale);

  final String locale;

  static final _nonDigit = RegExp(r'\D');
  static final _cents = RegExp(r'[.,]\d{1,2}$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final pasted = newValue.text.length - oldValue.text.length > 1;
    final typed = pasted
        ? newValue.text.replaceFirst(_cents, '')
        : newValue.text;
    final digits = typed.replaceAll(_nonDigit, '');
    if (digits.isEmpty) return TextEditingValue.empty;
    final number = digits.length > 15 ? null : int.parse(digits);
    // Refused here, so a stored amount is never out of range.
    if (number == null || number > maxAmountMinor) return oldValue;
    final text = NumberFormat.decimalPattern(
      locale.startsWith('id') ? 'id' : 'en',
    ).format(number);
    // The cursor stays after the same number of digits.
    var left = newValue.selection.end < 0 || typed != newValue.text
        ? digits.length
        : newValue.text
              .substring(0, newValue.selection.end)
              .replaceAll(_nonDigit, '')
              .length;
    var offset = 0;
    while (offset < text.length && left > 0) {
      if (!_nonDigit.hasMatch(text[offset])) left--;
      offset++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

class _WalletSheet extends ConsumerStatefulWidget {
  const _WalletSheet({required this.institution, this.wallet});

  final Institution institution;
  final SetupWallet? wallet;

  @override
  ConsumerState<_WalletSheet> createState() => _WalletSheetState();
}

class _WalletSheetState extends ConsumerState<_WalletSheet> {
  late var _type = widget.wallet?.type ?? widget.institution.type;
  late var _currency = widget.wallet?.currency ?? widget.institution.currency;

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
    // Whole units only: keeping the cents would multiply the amount by 100.
    if (_currency == 'USD' && currency != 'USD') {
      final whole = _balance.text.replaceFirst(RegExp(r'[.,]\d{0,2}$'), '');
      _balance.value = GroupedDigits(
        AppLocalizations.of(context).localeName,
      ).formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: whole));
    }
    setState(() {
      _currency = currency;
      _balanceError = null;
    });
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
    final taken = draft.wallets.any(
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
              formatMoney(maxAmountMinor, _currency, l10n.localeName),
            )
          : null;
    });
    if (_nameError != null || balance == null) return;
    final wallet = SetupWallet(
      id: old?.id ?? controller.newId(),
      name: name,
      institutionCode: code,
      institutionName: institutionName,
      type: _type,
      currency: _currency,
      budgeted: _budgeted,
      balanceMinor: balance,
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
    final base = ref.watch(setupControllerProvider.select((d) => d.currency));
    final wallet = widget.wallet;
    final title = wallet?.institutionName ?? widget.institution.name;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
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
            child: WalletCard(
              skin: widget.institution,
              title: title,
              minHeight: 170,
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
          ChoiceRow(
            idPrefix: SemanticsIds.setupWalletCurrencyItem,
            options: const [('IDR', 'IDR', 'IDR'), ('USD', 'USD', 'USD')],
            selected: _currency,
            onSelected: _setCurrency,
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
        Semantics(
          identifier: SemanticsIds.setupWalletSaveButton,
          child: FilledButton(
            onPressed: _save,
            child: Text(wallet == null ? l10n.walletsAdd : l10n.save),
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
