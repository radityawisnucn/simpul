import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/card_art.dart';
import '../../setup/presentation/wallet_card.dart';

typedef CardLook = ({String design, String? color});

/// Colours of the plain card; the brand colour comes first.
const _colors = [
  unsetCardColor,
  '#4A20D8',
  '#3B3EC4',
  '#0369A1',
  '#0F766E',
  '#7A3E9D',
  '#9D174D',
  '#475569',
  '#0A0B12',
];

/// Resolves to the look picked for [wallet], or null when closed.
Future<CardLook?> showCardEditSheet(BuildContext context, WalletView wallet) =>
    showSimpulSheet<CardLook>(context, (_) => _CardEdit(wallet));

class _CardEdit extends ConsumerStatefulWidget {
  const _CardEdit(this.wallet);

  final WalletView wallet;

  @override
  ConsumerState<_CardEdit> createState() => _CardEditState();
}

class _CardEditState extends ConsumerState<_CardEdit> {
  late var _design = widget.wallet.design;
  late var _color = widget.wallet.color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final w = widget.wallet;
    final skin = institutionFor(w.institutionCode);
    final art = ref.watch(cardArtProvider).value ?? const <String>[];
    final shown = designFor(skin.code, _design, art);
    final all = designsOf(skin.code, art);
    final changed = _design != w.design || _color != w.color;

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.titleMedium),
      ),
    );

    Widget tile(String design, String label) {
      final on = design == (shown ?? plainDesign);
      return Semantics(
        identifier: '${SemanticsIds.cardEditDesignItem}.$design',
        button: true,
        selected: on,
        label: label,
        excludeSemantics: true,
        onTap: () => setState(() => _design = design),
        child: GestureDetector(
          onTap: () => setState(() => _design = design),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                width: 2,
                color: on ? theme.colorScheme.onSurface : Colors.transparent,
              ),
            ),
            // The whole card in small, so its corners shrink with it.
            child: FittedBox(
              child: SizedBox(
                width: 320,
                child: MediaQuery.withNoTextScaling(
                  child: WalletCard(
                    skin: skin,
                    title: w.institutionName,
                    design: design,
                    color: _color,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget grid(List<Widget> tiles) => GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: 6,
      mainAxisSpacing: 6,
      childAspectRatio: cardRatio,
      children: tiles,
    );

    final debit = [
      for (final d in all)
        if (!isCreditDesign(d)) d,
    ];
    final credit = all.where(isCreditDesign).toList();

    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.cardEditCloseButton,
        onClose: () => Navigator.pop(context),
        middle: Text(l10n.cardEditTitle, style: theme.textTheme.titleMedium),
        confirmId: SemanticsIds.cardEditSaveButton,
        confirmLabel: l10n.save,
        onConfirm: !changed
            ? null
            : () => Navigator.pop<CardLook>(context, (
                design: _design ?? '',
                // Null keeps the colour; the brand's goes back to unset.
                color: _color == w.color ? null : _color ?? unsetCardColor,
              )),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: WalletCard(
              key: ValueKey((_design, _color)),
              skin: skin,
              title: w.institutionName,
              balance: formatMoney(w.balanceMinor, w.currency, l10n.localeName),
              design: _design,
              color: _color,
            ),
          ),
        ),
        if (shown == null) ...[
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              for (final hex in _colors)
                _Swatch(
                  hex: hex,
                  fill: hex == unsetCardColor
                      ? Color(skin.color)
                      : cardColor(hex)!,
                  selected: (_color ?? unsetCardColor) == hex,
                  onTap: () => setState(
                    () => _color = hex == unsetCardColor ? null : hex,
                  ),
                ),
            ],
          ),
        ],
        if (debit.isNotEmpty) ...[
          heading(l10n.cardEditDebit),
          grid([for (final d in debit) tile(d, designLabel(d))]),
        ],
        if (credit.isNotEmpty) ...[
          heading(l10n.cardEditCredit),
          grid([for (final d in credit) tile(d, designLabel(d))]),
        ],
        if (all.isNotEmpty) ...[
          heading(l10n.cardEditPlain),
          grid([tile(plainDesign, l10n.cardEditPlain)]),
        ],
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.hex,
    required this.fill,
    required this.selected,
    required this.onTap,
  });

  final String hex;
  final Color fill;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: '${SemanticsIds.cardEditColorItem}.${hex.substring(1)}',
    button: true,
    selected: selected,
    label: AppLocalizations.of(context).cardEditColor(hex),
    child: InkResponse(
      onTap: onTap,
      radius: 24,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fill,
            border: Border.all(color: Theme.of(context).colorScheme.outline),
          ),
          child: selected
              ? Icon(
                  Icons.check,
                  size: 18,
                  color: fill.computeLuminance() > 0.35
                      ? Colors.black
                      : Colors.white,
                )
              : null,
        ),
      ),
    ),
  );
}
