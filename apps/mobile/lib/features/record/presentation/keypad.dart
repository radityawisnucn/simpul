import 'package:flutter/material.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';

const _operators = '+−×÷';

/// The expression after [key]: digits, `000`, one of `+ − × ÷`, or `back`.
String pressKey(String expression, String key) {
  if (key == 'back') {
    return expression.isEmpty
        ? ''
        : expression.substring(0, expression.length - 1);
  }
  final endsInDigit =
      expression.isNotEmpty &&
      !_operators.contains(expression[expression.length - 1]);
  if (_operators.contains(key)) {
    if (expression.isEmpty) return '';
    // A second operator replaces the first.
    return endsInDigit
        ? '$expression$key'
        : '${expression.substring(0, expression.length - 1)}$key';
  }
  // No amount starts with a zero.
  if (!endsInDigit && (key == '0' || key == '000')) return expression;
  return expression.length + key.length > 30 ? expression : '$expression$key';
}

/// The calculator keypad of S24 (FR-TXN-12).
class Keypad extends StatelessWidget {
  const Keypad({super.key, required this.onKey});

  final ValueChanged<String> onKey;

  static const _rows = [
    ['1', '2', '3', '÷'],
    ['4', '5', '6', '×'],
    ['7', '8', '9', '−'],
    ['000', '0', 'back', '+'],
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final names = {
      '÷': l10n.keyDivide,
      '×': l10n.keyMultiply,
      '−': l10n.keySubtract,
      '+': l10n.keyAdd,
      'back': l10n.addBackspace,
    };

    Widget key(String k) => Expanded(
      child: Semantics(
        identifier: '${SemanticsIds.addKeyItem}.$k',
        label: names[k],
        child: TextButton(
          onPressed: () => onKey(k),
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 60),
            backgroundColor: _operators.contains(k)
                ? theme.colorScheme.secondaryContainer
                : theme.colorScheme.surface,
            foregroundColor: theme.colorScheme.onSurface,
            textStyle: theme.textTheme.headlineSmall,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: k == 'back'
              ? const Icon(Icons.backspace_outlined, size: 24)
              : FittedBox(fit: BoxFit.scaleDown, child: Text(k)),
        ),
      ),
    );

    return Column(
      spacing: 6,
      children: [
        for (final row in _rows)
          Row(spacing: 6, children: [for (final k in row) key(k)]),
      ],
    );
  }
}
