import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../semantics_ids.dart';
import 'choice_row.dart';
import 'grouped_digits.dart';
import 'money_keys.dart';
import 'sheet.dart';

/// Asks for one line of text. Returns it, or null when cancelled; it can be
/// saved once [valid] accepts what was typed. [subject] is what gets the name,
/// in small, and [ideas] are names to start from (ADR-0083).
Future<String?> askText(
  BuildContext context, {
  required String title,
  required String inputId,
  required String saveId,
  String initial = '',
  required bool Function(String) valid,
  int maxLength = 140,
  String? prefix,
  GroupedDigits? digits,
  Widget? subject,
  List<String> ideas = const [],
}) => showSimpulSheet<String>(
  context,
  answers: true,
  (_) => _AskSheet(
    title: title,
    inputId: inputId,
    saveId: saveId,
    initial: initial,
    valid: valid,
    maxLength: maxLength,
    prefix: prefix,
    digits: digits,
    subject: subject,
    ideas: ideas,
  ),
);

class _AskSheet extends StatefulWidget {
  const _AskSheet({
    required this.title,
    required this.inputId,
    required this.saveId,
    required this.initial,
    required this.valid,
    required this.maxLength,
    this.prefix,
    this.digits,
    this.subject,
    this.ideas = const [],
  });

  final String title;
  final String inputId;
  final String saveId;
  final String initial;
  final bool Function(String) valid;
  final int maxLength;
  final String? prefix;

  /// Set for a number.
  final GroupedDigits? digits;
  final Widget? subject;
  final List<String> ideas;

  @override
  State<_AskSheet> createState() => _AskSheetState();
}

class _AskSheetState extends State<_AskSheet> {
  late final _field = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _save() {
    final text = _field.text;
    if (widget.valid(text)) Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final decoration = InputDecoration(prefixText: widget.prefix);
    final style = theme.textTheme.titleLarge;
    return SheetBody(
      header: ListenableBuilder(
        listenable: _field,
        builder: (context, _) => SheetHeader(
          closeId: SemanticsIds.askCloseButton,
          onClose: () => Navigator.pop(context),
          middle: Text(
            widget.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          confirmId: widget.saveId,
          confirmLabel: l10n.save,
          onConfirm: widget.valid(_field.text) ? _save : null,
        ),
      ),
      children: [
        if (widget.subject case final subject?) ...[
          ExcludeSemantics(child: Center(child: subject)),
          const SizedBox(height: 20),
        ],
        Semantics(
          identifier: widget.inputId,
          label: widget.title,
          child: switch (widget.digits) {
            final digits? => MoneyTextField(
              controller: _field,
              digits: digits,
              autofocus: true,
              style: style,
              decoration: decoration,
            ),
            null => TextField(
              controller: _field,
              autofocus: true,
              maxLength: widget.maxLength,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              style: style,
              decoration: decoration,
            ),
          },
        ),
        if (widget.ideas.isNotEmpty) ...[
          const SizedBox(height: 8),
          ListenableBuilder(
            listenable: _field,
            builder: (context, _) => ChoiceRow<String>(
              options: [
                for (final (i, idea) in widget.ideas.indexed)
                  (idea, '$i', idea),
              ],
              selected: _field.text.trim(),
              onSelected: (idea) => _field.value = TextEditingValue(
                text: idea,
                selection: TextSelection.collapsed(offset: idea.length),
              ),
              idPrefix: SemanticsIds.askIdeaItem,
            ),
          ),
        ],
      ],
    );
  }
}
