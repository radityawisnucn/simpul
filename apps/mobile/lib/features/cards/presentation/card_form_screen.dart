import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api_error.dart';
import '../../../core/design/select_field.dart';
import '../../../core/design/simpul_field.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/member_card.dart';
import 'card_face.dart';
import 'cards_controller.dart';
import 'cards_messages.dart';
import 'member_cards.dart' show cardCategoryLabel;

/// S62: a new card with a live preview, in a sheet; with an [id], the same
/// form edits that card (ADR-0061).
class CardFormScreen extends ConsumerStatefulWidget {
  const CardFormScreen({super.key, this.id, this.onInput});

  final String? id;

  /// Takes what was filled in instead of saving it: setup has no account yet
  /// (ADR-0069).
  final ValueChanged<
    ({
      String name,
      String number,
      CodeFormat format,
      Color color,
      CardCategory category,
      String? note,
    })
  >?
  onInput;

  @override
  ConsumerState<CardFormScreen> createState() => _CardFormScreenState();
}

class _CardFormScreenState extends ConsumerState<CardFormScreen> {
  final _name = TextEditingController();
  final _number = TextEditingController();
  final _note = TextEditingController();
  var _format = CodeFormat.code128;
  var _color = colorOfHex(cardPalette.first);
  CardDesign _design = CardDesign.rings;
  var _category = CardCategory.other;
  // Errors show once the user has tried to save.
  var _submitted = false;
  var _sending = false;
  // `field -> code` the server refused, until that field is edited.
  var _serverErrors = <String, String>{};
  Object? _failure;

  @override
  void initState() {
    super.initState();
    final id = widget.id;
    final card = id == null
        ? null
        : ref
              .read(cardsProvider)
              .value
              ?.cards
              .where((c) => c.id == id)
              .firstOrNull;
    if (card != null) {
      _name.text = card.name;
      _number.text = card.number;
      _note.text = card.note ?? '';
      _format = card.format;
      _color = card.color;
      _design = card.design;
      _category = card.category;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    _note.dispose();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/cards');

  String? _message(AppLocalizations l10n, String field, String? local) {
    final key = local ?? _serverErrors[field];
    return switch (key) {
      null => null,
      CardError.required || 'REQUIRED' => l10n.cardsErrRequired,
      CardError.tooLong || 'TOO_LONG' => switch (field) {
        'name' => l10n.cardsErrNameLong,
        'note' => l10n.cardsErrNoteLong,
        _ => l10n.cardsErrNumberLong,
      },
      CardError.charset => l10n.cardsErrCharset,
      CardError.ean13Length => l10n.cardsErrEanLength,
      CardError.checkDigit => l10n.cardsErrCheckDigit,
      _ => l10n.cardsErrNumberInvalid,
    };
  }

  Future<void> _save() async {
    if (_sending) return;
    final invalid =
        validateCardName(_name.text) != null ||
        validateCardNumber(_number.text, _format) != null ||
        validateCardNote(_note.text) != null;
    if (invalid) {
      setState(() => _submitted = true);
      return;
    }
    if (widget.onInput case final take?) {
      final note = _note.text.trim();
      take((
        name: _name.text.trim(),
        number: _number.text.trim(),
        format: _format,
        color: _color,
        category: _category,
        note: note.isEmpty ? null : note,
      ));
      return _close();
    }
    setState(() {
      _sending = true;
      _failure = null;
      _serverErrors = {};
    });
    final controller = ref.read(cardsProvider.notifier);
    final id = widget.id;
    try {
      if (id == null) {
        await controller.create(
          name: _name.text,
          number: _number.text,
          format: _format,
          color: _color,
          category: _category,
          note: _note.text,
        );
      } else {
        await controller.edit(
          id,
          name: _name.text,
          number: _number.text,
          format: _format,
          color: _color,
          category: _category,
          note: _note.text,
        );
      }
      if (mounted) _close();
    } catch (e) {
      if (!mounted) return;
      final shown = {
        for (final f in fieldErrors(e).entries)
          if (const {'name', 'cardNumber', 'note'}.contains(f.key))
            f.key: f.value,
      };
      setState(() {
        _sending = false;
        _serverErrors = shown;
        _failure = shown.isEmpty ? e : null;
      });
    }
  }

  void _edited(String field) => setState(() {
    _serverErrors = {..._serverErrors}..remove(field);
    _failure = null;
  });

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
    final noteError = _submitted ? validateCardNote(_note.text) : null;
    final editing = widget.id != null;

    final formats = [
      (CodeFormat.qr, 'qr', l10n.cardsFormatQr),
      (CodeFormat.code128, 'code128', l10n.cardsFormatCode128),
      (CodeFormat.ean13, 'ean13', l10n.cardsFormatEan13),
      (CodeFormat.code39, 'code39', l10n.cardsFormatCode39),
    ];

    return SimpulPage(
      title: editing ? l10n.cardsEditTitle : l10n.cardsNewTitle,
      backId: SemanticsIds.cardFormCloseButton,
      onBack: _close,
      actions: [
        if (_failure case final e?)
          Semantics(
            identifier: SemanticsIds.cardFormErrorText,
            liveRegion: true,
            child: Text(
              cardsFailureText(l10n, e),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall!.copyWith(color: colors.error),
            ),
          ),
        Semantics(
          identifier: SemanticsIds.cardFormSaveButton,
          child: FilledButton(
            onPressed: _sending ? null : _save,
            child: _sending
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 10,
                    children: [
                      const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      Text(l10n.reviewSaving),
                    ],
                  )
                : Text(l10n.cardsSave),
          ),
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
              color: _color,
              design: _design,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            for (final (i, hex) in cardPalette.indexed)
              _ColorDot(
                id: '${SemanticsIds.cardFormColorItem}.$i',
                label: l10n.cardsColor(i + 1),
                color: colorOfHex(hex),
                selected: colorOfHex(hex) == _color,
                onTap: () => setState(() => _color = colorOfHex(hex)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(
          identifier: SemanticsIds.cardFormNameInput,
          child: SimpulField(
            label: l10n.cardsName,
            controller: _name,
            error: _message(l10n, 'name', nameError),
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => _edited('name'),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          identifier: SemanticsIds.cardFormNumberInput,
          child: SimpulField(
            label: l10n.cardsNumber,
            controller: _number,
            error: _message(l10n, 'cardNumber', numberError),
            keyboardType: _format == CodeFormat.ean13
                ? TextInputType.number
                : TextInputType.text,
            textCapitalization: _format == CodeFormat.code39
                ? TextCapitalization.characters
                : TextCapitalization.none,
            onChanged: (_) => _edited('cardNumber'),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          identifier: SemanticsIds.cardFormNoteInput,
          child: SimpulField(
            label: l10n.cardsNote,
            hint: l10n.cardsNoteHint,
            controller: _note,
            error: _message(l10n, 'note', noteError),
            onChanged: (_) => _edited('note'),
          ),
        ),
        const SizedBox(height: 8),
        SelectField<CardCategory>(
          id: SemanticsIds.cardFormCategoryButton,
          label: l10n.cardsCategory,
          selected: _category,
          onSelected: (c) => setState(() => _category = c),
          options: [
            for (final c in CardCategory.values)
              (
                value: c,
                id: '${SemanticsIds.cardFormCategoryItem}.${c.name}',
                label: cardCategoryLabel(l10n, c),
                leading: null,
              ),
          ],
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
                            onTap: () {
                              _edited('cardNumber');
                              setState(() => _format = value);
                            },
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
