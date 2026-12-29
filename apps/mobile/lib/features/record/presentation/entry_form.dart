import 'package:flutter/material.dart';

import '../../../core/design/fit_line.dart';
import '../../../core/design/motion.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money/data/money_repository.dart' show JournalCategory;
import '../../money_view/calc.dart';
import 'accounts.dart';
import 'categories.dart';
import 'entry_parts.dart';
import 'keypad.dart';

/// Between the parts of an entry sheet.
const entryGap = 12.0;

/// How high every row is, at least.
const entryRow = 52.0;

/// What recording, reading and changing a transaction look like: the amount,
/// then one row for each thing about it. Rows are all as high, and what a row
/// offers opens under it.
class EntryForm extends StatelessWidget {
  const EntryForm({
    super.key,
    required this.amount,
    required this.rows,
    this.hint = '',
    this.warning,
    this.onAmount,
  });

  final String amount;

  /// Under the amount: what is there to spend.
  final String hint;

  /// Takes the place of [hint].
  final String? warning;

  /// Null while the amount cannot change.
  final VoidCallback? onAmount;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final big = theme.textTheme.headlineLarge!;
    final small = theme.textTheme.bodySmall!;
    final card = SimpulCard(
      child: InkWell(
        onTap: onAmount,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              FitLine(
                style: big,
                alignment: Alignment.center,
                child: Text(amount, style: big),
              ),
              // Its line is always there, so a warning moves nothing.
              Semantics(
                container: true,
                identifier: warning == null
                    ? SemanticsIds.addHintText
                    : SemanticsIds.addWarningText,
                liveRegion: warning != null,
                child: FitLine(
                  style: small,
                  alignment: Alignment.center,
                  child: Text(
                    warning ?? hint,
                    style: warning == null
                        ? small.copyWith(color: colors.onSurfaceVariant)
                        : small.copyWith(
                            color: colors.error,
                            fontWeight: FontWeight.w600,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: entryGap,
      children: [
        Semantics(
          // The web engine drops the identifier of a node that turns into a
          // button: another key, another node.
          key: ValueKey(onAmount == null),
          identifier: SemanticsIds.addAmountText,
          liveRegion: onAmount != null,
          button: onAmount != null,
          child: onAmount == null ? card : PressScale(child: card),
        ),
        RowCard(children: rows),
      ],
    );
  }
}

/// The note as a row of [EntryForm]; without a [controller] it only shows.
class NoteRow extends StatelessWidget {
  const NoteRow({
    super.key,
    this.controller,
    this.text,
    this.enabled = true,
    this.onChanged,
    this.buttons = const [],
  });

  final TextEditingController? controller;
  final String? text;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  /// At the end: other ways to fill the form.
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodyLarge!;
    final quiet = style.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: entryRow),
      child: controller == null
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                text ?? l10n.journalNoNote,
                style: text == null ? quiet : style,
              ),
            )
          : Row(
              children: [
                Expanded(
                  child: Semantics(
                    identifier: SemanticsIds.addNoteInput,
                    label: l10n.journalNote,
                    child: TextField(
                      controller: controller,
                      enabled: enabled,
                      maxLength: 140,
                      style: style,
                      onChanged: onChanged,
                      // The card is its box.
                      decoration: InputDecoration(
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        hintText: l10n.addNoteHint,
                        hintStyle: quiet,
                        counterText: '',
                      ),
                    ),
                  ),
                ),
                ...buttons,
                if (buttons.isNotEmpty) const SizedBox(width: 4),
              ],
            ),
    );
  }
}

/// One thing about the transaction, 52 high like every other row. With
/// [onTap] it is a button, and what it offers opens under it in the card
/// (ADR-0059).
class EntryRow extends StatelessWidget {
  const EntryRow({
    super.key,
    required this.id,
    required this.label,
    required this.value,
    this.leading,
    this.onTap,
    this.panel,
  });

  final String? id;
  final String label;
  final String value;
  final Widget? leading;
  final VoidCallback? onTap;

  /// Null while it is closed.
  final Widget? panel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: entryRow),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          spacing: 8,
          children: [
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodyLarge!.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      if (leading != null) SizedBox(width: 32, child: leading),
                      Flexible(
                        child: Text(value, style: theme.textTheme.titleMedium),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                panel == null ? Icons.expand_more : Icons.expand_less,
                size: 20,
                color: colors.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onTap == null)
          MergeSemantics(
            // The web engine drops the identifier of a node that turns into a
            // button: another key, another node.
            key: const ValueKey('plain'),
            child: Semantics(identifier: id, child: row),
          )
        else
          MergeSemantics(
            child: Semantics(
              identifier: id,
              button: true,
              expanded: panel != null,
              child: InkWell(onTap: onTap, child: row),
            ),
          ),
        SmoothSize(
          child: panel == null
              ? const SizedBox(width: double.infinity)
              : InSight(child: panel!),
        ),
      ],
    );
  }
}

/// The first day the server takes: five years back.
DateTime firstEntryDay(DateTime now) =>
    DateTime(now.year - 5, now.month, now.day + 1);

/// The calculator, a sheet of its own on top of the form (FR-TXN-12). The
/// form follows every key; the cross puts back what was there.
Future<void> showCalculator(
  BuildContext context, {
  required String title,
  required String keys,
  required String Function(int minor) format,
  required ValueChanged<String> onChanged,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showSimpulSheet<void>(
    context,
    stacks: true,
    (_) => _Calculator(
      title: title,
      keys: keys,
      format: format,
      onChanged: onChanged,
    ),
  );
}

class _Calculator extends StatefulWidget {
  const _Calculator({
    required this.title,
    required this.keys,
    required this.format,
    required this.onChanged,
  });

  final String title;
  final String keys;
  final String Function(int minor) format;
  final ValueChanged<String> onChanged;

  @override
  State<_Calculator> createState() => _CalculatorState();
}

class _CalculatorState extends State<_Calculator> {
  late var _keys = widget.keys;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final big = theme.textTheme.headlineLarge!;
    final small = theme.textTheme.bodyMedium!;
    final amount = evaluate(_keys);
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.calcCloseButton,
        onClose: () {
          widget.onChanged(widget.keys);
          Navigator.pop(context);
        },
        middle: Text(widget.title, style: theme.textTheme.titleMedium),
        confirmId: SemanticsIds.calcDoneButton,
        confirmLabel: l10n.calcDone,
        onConfirm: () => Navigator.pop(context),
      ),
      children: [
        Semantics(
          identifier: SemanticsIds.calcAmountText,
          liveRegion: true,
          child: FitLine(
            style: big,
            alignment: Alignment.center,
            child: Text(widget.format(amount ?? 0), style: big),
          ),
        ),
        const SizedBox(height: 4),
        // The sum being typed, once there is one; its room is always there.
        FitLine(
          style: small,
          alignment: Alignment.center,
          child: Text(
            amount == null
                ? l10n.addBadAmount
                : RegExp('[+−×÷]').hasMatch(_keys)
                ? _keys
                : '',
            style: small.copyWith(
              color: amount == null ? colors.error : colors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: entryGap),
        Keypad(
          onKey: (k) {
            setState(() => _keys = pressKey(_keys, k));
            widget.onChanged(_keys);
          },
        ),
      ],
    );
  }
}

/// The categories of a kind of entry; [none] offers to go without.
List<PickOption<({String? id})>> categoryOptions(
  AppLocalizations l10n,
  List<JournalCategory> categories, {
  required bool none,
}) => [
  if (none)
    (
      id: '${SemanticsIds.addCategoryOption}.none',
      label: l10n.billsNoChoice,
      value: null,
      leading: null,
      group: null,
      result: (id: null),
    ),
  for (final c in categories)
    (
      id: '${SemanticsIds.addCategoryOption}.${c.code}',
      label: categoryName(l10n, c.code),
      value: null,
      leading: null,
      group: null,
      result: (id: c.id),
    ),
];
