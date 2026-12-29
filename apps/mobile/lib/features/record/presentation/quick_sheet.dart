import 'package:flutter/material.dart';

import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';

/// Resolves to the line the user typed for the form below, or null when closed.
Future<String?> showQuickSheet(BuildContext context) =>
    showSimpulSheet<String>(context, (_) => const _QuickSheet(), answers: true);

class _QuickSheet extends StatefulWidget {
  const _QuickSheet();

  @override
  State<_QuickSheet> createState() => _QuickSheetState();
}

class _QuickSheetState extends State<_QuickSheet> {
  final _line = TextEditingController();

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }

  void _send() {
    final text = _line.text.trim();
    if (text.isNotEmpty) Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.quickBackButton,
        onClose: () => Navigator.pop(context),
        middle: Text(l10n.addMenuQuick, style: theme.textTheme.titleMedium),
      ),
      children: [
        Text(
          l10n.quickHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, text) in [
              l10n.quickExample1,
              l10n.quickExample2,
              l10n.quickExample3,
            ].indexed)
              Semantics(
                identifier: '${SemanticsIds.quickExampleItem}.${i + 1}',
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: colors.surface,
                    minimumSize: const Size(44, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: const StadiumBorder(),
                    textStyle: theme.textTheme.labelMedium,
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                  onPressed: () => setState(() => _line.text = text),
                  child: Text(text),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Semantics(
          identifier: SemanticsIds.addQuickInput,
          child: TextField(
            controller: _line,
            autofocus: true,
            maxLength: 200,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _send(),
            decoration: InputDecoration(
              hintText: l10n.quickExample1,
              counterText: '',
              suffixIcon: Padding(
                padding: const EdgeInsets.all(4),
                child: Semantics(
                  identifier: SemanticsIds.addQuickFillButton,
                  child: IconButton.filled(
                    icon: const Icon(Icons.arrow_upward),
                    tooltip: l10n.addQuickFill,
                    onPressed: _send,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
