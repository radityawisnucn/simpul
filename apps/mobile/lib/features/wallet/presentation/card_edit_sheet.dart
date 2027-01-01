import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../setup/domain/institutions.dart';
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

/// Resolves to the look picked for a Wallet, or null when closed. [colors]
/// offers colours for the plain card.
Future<CardLook?> showCardEditSheet(
  BuildContext context, {
  required Institution skin,
  required String title,
  String? balance,
  String? design,
  String? color,
  bool colors = false,
}) => showSimpulSheet<CardLook>(
  context,
  (_) => _CardEdit(
    skin: skin,
    title: title,
    balance: balance,
    design: design,
    color: color,
    colors: colors,
  ),
  answers: true,
);

class _CardEdit extends ConsumerStatefulWidget {
  const _CardEdit({
    required this.skin,
    required this.title,
    required this.balance,
    required this.design,
    required this.color,
    required this.colors,
  });

  final Institution skin;
  final String title;
  final String? balance;
  final String? design;
  final String? color;
  final bool colors;

  @override
  ConsumerState<_CardEdit> createState() => _CardEditState();
}

class _CardEditState extends ConsumerState<_CardEdit> {
  late var _design = widget.design;
  late var _color = widget.color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final skin = widget.skin;
    final art = ref.watch(cardArtProvider).value ?? const <String>[];
    final shown = designFor(skin.code, _design, art);
    final all = designsOf(skin.code, art);
    final changed = _design != widget.design || _color != widget.color;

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
                    title: widget.title,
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
      ),
      foot: Semantics(
        identifier: SemanticsIds.cardEditSaveButton,
        child: FilledButton(
          onPressed: !changed
              ? null
              : () => Navigator.pop<CardLook>(context, (
                  design: _design ?? '',
                  // Null keeps the colour; the brand's goes back to unset.
                  color: _color == widget.color
                      ? null
                      : _color ?? unsetCardColor,
                )),
          child: Text(l10n.save),
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: WalletCard(
              key: ValueKey((_design, _color)),
              skin: skin,
              title: widget.title,
              balance: widget.balance,
              design: _design,
              color: _color,
            ),
          ),
        ),
        if (shown == null && widget.colors) ...[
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
