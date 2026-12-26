import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/gen/app_localizations.dart';

/// Asks for one line of text. Returns it, or null when cancelled; the
/// dialog stays open until [valid] accepts what was typed.
Future<String?> askText(
  BuildContext context, {
  required String title,
  required String inputId,
  required String saveId,
  String initial = '',
  required bool Function(String) valid,
  bool numeric = false,
  int maxLength = 140,
  String? prefix,
  List<TextInputFormatter>? formatters,
}) => showDialog<String>(
  context: context,
  builder: (_) => _AskDialog(
    title: title,
    inputId: inputId,
    saveId: saveId,
    initial: initial,
    valid: valid,
    numeric: numeric,
    maxLength: maxLength,
    prefix: prefix,
    formatters: formatters,
  ),
);

class _AskDialog extends StatefulWidget {
  const _AskDialog({
    required this.title,
    required this.inputId,
    required this.saveId,
    required this.initial,
    required this.valid,
    required this.numeric,
    required this.maxLength,
    this.prefix,
    this.formatters,
  });

  final String title;
  final String inputId;
  final String saveId;
  final String initial;
  final bool Function(String) valid;
  final bool numeric;
  final int maxLength;
  final String? prefix;
  final List<TextInputFormatter>? formatters;

  @override
  State<_AskDialog> createState() => _AskDialogState();
}

class _AskDialogState extends State<_AskDialog> {
  late final _field = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: Semantics(
        identifier: widget.inputId,
        child: TextField(
          controller: _field,
          autofocus: true,
          keyboardType: widget.numeric
              ? const TextInputType.numberWithOptions(decimal: true)
              : null,
          maxLength: widget.numeric ? null : widget.maxLength,
          inputFormatters: widget.formatters,
          decoration: InputDecoration(
            prefixText: widget.prefix,
            floatingLabelBehavior: FloatingLabelBehavior.always,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        Semantics(
          container: true,
          identifier: widget.saveId,
          child: TextButton(
            onPressed: () {
              final text = _field.text;
              if (!widget.valid(text)) return;
              Navigator.pop(context, text);
            },
            child: Text(l10n.save),
          ),
        ),
      ],
    );
  }
}
