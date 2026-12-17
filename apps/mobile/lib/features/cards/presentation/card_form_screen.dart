import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/simpul_field.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/member_card.dart';
import 'card_face.dart';
import 'cards_controller.dart';

/// Colours of the four design tiles, as drawn in the mockup.
const _tileColor = {
  CardDesign.rings: 1,
  CardDesign.waves: 6,
  CardDesign.squares: 2,
  CardDesign.plain: 5,
};

/// S62: a new card with a live preview.
class CardFormScreen extends ConsumerStatefulWidget {
  const CardFormScreen({super.key});

  @override
  ConsumerState<CardFormScreen> createState() => _CardFormScreenState();
}

class _CardFormScreenState extends ConsumerState<CardFormScreen> {
  final _name = TextEditingController();
  final _number = TextEditingController();
  final _note = TextEditingController();
  var _format = CodeFormat.code128;
  var _color = 0;
  var _design = CardDesign.rings;
  // Errors show once the user has tried to save.
  var _submitted = false;
  var _full = false;

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    _note.dispose();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/cards');

  String? _message(AppLocalizations l10n, String? key, {required bool name}) =>
      switch (key) {
        null => null,
        CardError.required => l10n.cardsErrRequired,
        CardError.tooLong =>
          name ? l10n.cardsErrNameLong : l10n.cardsErrNumberLong,
        CardError.charset => l10n.cardsErrCharset,
        CardError.ean13Length => l10n.cardsErrEanLength,
        _ => l10n.cardsErrCheckDigit,
      };

  void _save() {
    final invalid =
        validateCardName(_name.text) != null ||
        validateCardNumber(_number.text, _format) != null;
    if (invalid) {
      setState(() => _submitted = true);
      return;
    }
    final card = ref
        .read(cardsProvider.notifier)
        .add(
          name: _name.text,
          note: _note.text,
          number: _number.text,
          format: _format,
          colorIndex: _color,
          design: _design,
        );
    if (card == null) {
      setState(() => _full = true);
      return;
    }
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final name = _name.text.trim();
    final number = _number.text.trim();
    final note = _note.text.trim();
    final nameError = _submitted ? validateCardName(_name.text) : null;
    final numberError = _submitted
        ? validateCardNumber(_number.text, _format)
        : null;
    void refresh(String _) => setState(() => _full = false);

    final formats = [
      (CodeFormat.code128, 'code128', l10n.cardsFormatCode128),
      (CodeFormat.ean13, 'ean13', l10n.cardsFormatEan13),
      (CodeFormat.code39, 'code39', l10n.cardsFormatCode39),
    ];
    final designs = [
      (CardDesign.rings, l10n.cardsDesignRings),
      (CardDesign.waves, l10n.cardsDesignWaves),
      (CardDesign.squares, l10n.cardsDesignSquares),
      (CardDesign.plain, l10n.cardsDesignPlain),
    ];

    return SimpulPage(
      compact: true,
      title: l10n.cardsNewTitle,
      backId: SemanticsIds.cardFormCloseButton,
      backIcon: Icons.close,
      onBack: _close,
      actions: [
        if (_full)
          Semantics(
            identifier: SemanticsIds.cardFormErrorText,
            liveRegion: true,
            child: Text(
              l10n.cardsErrLimit(maxCards),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall!.copyWith(color: colors.error),
            ),
          ),
        Semantics(
          identifier: SemanticsIds.cardFormSaveButton,
          child: FilledButton(onPressed: _save, child: Text(l10n.cardsSave)),
        ),
      ],
      children: [
        Semantics(
          identifier: SemanticsIds.cardFormPreviewImage,
          container: true,
          child: CardFace(
            minHeight: 150,
            data: (
              name: name.isEmpty ? l10n.cardsPreviewName : name,
              note: note.isEmpty ? null : note,
              lastFour: number.isEmpty
                  ? ''
                  : number.length <= 4
                  ? number
                  : number.substring(number.length - 4),
              favorite: false,
              colorIndex: _color,
              design: _design,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.cardsDesign,
          style: theme.textTheme.bodySmall!.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          spacing: 8,
          children: [
            for (final (design, label) in designs)
              Expanded(
                child: _DesignTile(
                  id: '${SemanticsIds.cardFormDesignItem}.${design.name}',
                  label: label,
                  colorIndex: _tileColor[design]!,
                  selected: design == _design,
                  onTap: () => setState(() => _design = design),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            for (var i = 0; i < cardColorCount; i++)
              _ColorDot(
                id: '${SemanticsIds.cardFormColorItem}.$i',
                label: l10n.cardsColor(i + 1),
                color: cardBaseColor(i),
                selected: i == _color,
                onTap: () => setState(() => _color = i),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(
          identifier: SemanticsIds.cardFormNameInput,
          child: SimpulField(
            label: l10n.cardsName,
            controller: _name,
            error: _message(l10n, nameError, name: true),
            textCapitalization: TextCapitalization.words,
            onChanged: refresh,
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          identifier: SemanticsIds.cardFormNumberInput,
          child: SimpulField(
            label: l10n.cardsNumber,
            controller: _number,
            error: _message(l10n, numberError, name: false),
            keyboardType: _format == CodeFormat.ean13
                ? TextInputType.number
                : TextInputType.text,
            textCapitalization: _format == CodeFormat.code39
                ? TextCapitalization.characters
                : TextCapitalization.none,
            onChanged: refresh,
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          identifier: SemanticsIds.cardFormNoteInput,
          child: SimpulField(
            label: l10n.cardsNote,
            hint: l10n.cardsNoteHint,
            controller: _note,
            onChanged: refresh,
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          container: true,
          label: l10n.cardsFormat,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  for (final (value, id, label) in formats)
                    Expanded(
                      child: Semantics(
                        identifier: '${SemanticsIds.cardFormFormatItem}.$id',
                        selected: value == _format,
                        button: true,
                        child: Material(
                          color: value == _format
                              ? colors.surface
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => setState(() => _format = value),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 44),
                              child: Center(
                                child: Text(
                                  label,
                                  style: theme.textTheme.labelMedium!.copyWith(
                                    color: value == _format
                                        ? colors.onSurface
                                        : colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DesignTile extends StatelessWidget {
  const _DesignTile({
    required this.id,
    required this.label,
    required this.colorIndex,
    required this.selected,
    required this.onTap,
  });

  final String id;
  final String label;
  final int colorIndex;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (from, to) = cardGradient(colorIndex);
    final radius = BorderRadius.circular(14);
    return Semantics(
      identifier: id,
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Ink(
          height: 48,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [from, to],
            ),
            border: selected
                ? Border.all(
                    color: Theme.of(context).colorScheme.onSurface,
                    width: 2,
                  )
                : null,
          ),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelMedium!.copyWith(color: Palet.putih),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.id,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String id;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: id,
    label: label,
    selected: selected,
    button: true,
    child: InkResponse(
      onTap: onTap,
      radius: 22,
      child: SizedBox.square(
        dimension: 44,
        child: Center(
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: selected
                  ? Border.all(
                      color: Theme.of(context).colorScheme.onSurface,
                      width: 2,
                    )
                  : null,
            ),
          ),
        ),
      ),
    ),
  );
}
