import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/gen/app_localizations.dart';
import '../calc.dart';
import 'motion.dart';

/// The expression after [key]: digits, `00`, `000`, one of `+ − × ÷`, `back`,
/// `C` for none, `=` for the result, or `.` where a number may have [decimals].
String pressKey(String expression, String key, {int decimals = 0}) {
  if (key == 'C') return '';
  if (key == '=') {
    final n = calculate(expression, decimals: decimals);
    if (n == null || n <= BigInt.zero) return expression;
    return plainUnits(n, decimals);
  }
  if (key == 'back') {
    return expression.isEmpty
        ? ''
        : expression.substring(0, expression.length - 1);
  }
  final starts =
      expression.isEmpty ||
      operators.contains(expression[expression.length - 1]);
  if (operators.contains(key)) {
    if (expression.isEmpty) return '';
    // A second operator replaces the first.
    return starts
        ? '${expression.substring(0, expression.length - 1)}$key'
        : '$expression$key';
  }
  if (expression.length + key.length > 30) return expression;
  if (decimals == 0) {
    // No amount starts with a zero.
    if (starts && key.startsWith('0')) return expression;
    return '$expression$key';
  }
  final number = expression.split(RegExp('[$operators]')).last;
  final mark = number.indexOf('.');
  if (key == '.') {
    if (mark >= 0) return expression;
    return starts ? '${expression}0.' : '$expression.';
  }
  if (mark >= 0 && number.length - mark - 1 + key.length > decimals) {
    return expression;
  }
  // "0" then a digit is that digit, "0." goes on.
  return number == '0'
      ? '${expression.substring(0, expression.length - 1)}$key'
      : '$expression$key';
}

/// The keypad of every amount (FR-TXN-12), after Worthful (ADR-0074): round
/// keys with the operators beside the digits. The tall key works out a sum
/// and, without one, does [onDone]. Each key is named [itemId] and what it
/// types.
class Keypad extends StatelessWidget {
  const Keypad({
    super.key,
    required this.onKey,
    required this.itemId,
    required this.summing,
    this.mark,
    this.onDone,
    this.doneId,
  });

  final ValueChanged<String> onKey;
  final String itemId;

  /// There is a sum to work out.
  final bool summing;

  /// The decimal mark, where a number may have decimals; it types `.`.
  final String? mark;
  final VoidCallback? onDone;
  final String? doneId;

  static const keyHeight = 46.0;
  static const _gap = 7.0;
  static const height = 5 * keyHeight + 4 * _gap;

  static bool isSum(String expression) =>
      expression.contains(RegExp('[$operators]'));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final names = {
      '÷': l10n.keyDivide,
      '×': l10n.keyMultiply,
      '−': l10n.keySubtract,
      '+': l10n.keyAdd,
      'back': l10n.addBackspace,
      '.': l10n.keyDecimal,
      'C': l10n.keyClear,
      '=': l10n.keyEquals,
    };

    Widget key(String k, {double height = keyHeight}) {
      final done = k == '=' && !summing;
      final on = !done || onDone != null;
      final main = k == '=';
      final ink = main ? colors.surface : colors.onSurface;
      return Semantics(
        identifier: done && doneId != null ? doneId : '$itemId.$k',
        label: done ? l10n.moneyKeysDone : names[k],
        button: true,
        enabled: on,
        excludeSemantics: names.containsKey(k),
        onTap: !on || !names.containsKey(k)
            ? null
            : () => done ? onDone!() : onKey(k),
        child: PressScale(
          child: Material(
            color: main
                ? colors.onSurface.withValues(alpha: on ? 1 : 0.3)
                : colors.surface,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: !on
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      done ? onDone!() : onKey(k);
                    },
              onLongPress: k == 'back' ? () => onKey('C') : null,
              child: SizedBox(
                height: height,
                width: double.infinity,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: motionOf(context),
                    child: switch (k) {
                      'back' => Icon(
                        Icons.backspace_outlined,
                        size: 21,
                        color: ink,
                      ),
                      '=' when done => Icon(
                        Icons.check,
                        key: const ValueKey('done'),
                        color: ink,
                      ),
                      _ => Text(
                        k == '.' ? mark! : k,
                        style: theme.textTheme.titleLarge!.copyWith(color: ink),
                      ),
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget row(List<String> keys) => Row(
      spacing: _gap,
      children: [for (final k in keys) Expanded(child: key(k))],
    );
    return MediaQuery.withClampedTextScaling(
      // The keys are as large at any text size.
      maxScaleFactor: 1.3,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: _gap,
        children: [
          row(['C', '÷', '×', 'back']),
          row(['7', '8', '9', '−']),
          row(['4', '5', '6', '+']),
          Row(
            spacing: _gap,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  spacing: _gap,
                  children: [
                    row(['1', '2', '3']),
                    row(['000', '0', mark == null ? '00' : '.']),
                  ],
                ),
              ),
              Expanded(child: key('=', height: 2 * keyHeight + _gap)),
            ],
          ),
        ],
      ),
    );
  }
}
