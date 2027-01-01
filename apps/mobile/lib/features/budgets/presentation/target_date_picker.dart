import 'package:flutter/material.dart';

import '../../../core/design/range_calendar.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';

/// A calendar in the sheet itself: tomorrow to 30 years out, opening at
/// [initial] (or the first day when it is earlier or missing).
class TargetCalendar extends StatelessWidget {
  const TargetCalendar({
    super.key,
    required this.today,
    required this.initial,
    required this.onChanged,
  });

  final DateTime today;
  final DateTime? initial;
  final ValueChanged<DateTime> onChanged;

  static DateTime firstDay(DateTime today) =>
      today.add(const Duration(days: 1));

  @override
  Widget build(BuildContext context) {
    final first = firstDay(today);
    final at = initial;
    return DayCalendar(
      idPrefix: SemanticsIds.targetDayItem,
      day: at != null && at.isAfter(first) ? at : first,
      first: DateUtils.dateOnly(first),
      last: DateTime(today.year + 30),
      onPick: onChanged,
    );
  }
}

/// Asks for a new target date in a sheet; null when dismissed.
Future<DateTime?> pickTargetDate(
  BuildContext context,
  DateTime today, {
  DateTime? initial,
}) => showSimpulSheet<DateTime>(
  context,
  (_) => _DateSheet(today: today, initial: initial),
  answers: true,
);

class _DateSheet extends StatefulWidget {
  const _DateSheet({required this.today, this.initial});

  final DateTime today;
  final DateTime? initial;

  @override
  State<_DateSheet> createState() => _DateSheetState();
}

class _DateSheetState extends State<_DateSheet> {
  late var _date = widget.initial?.isAfter(widget.today) ?? false
      ? widget.initial!
      : TargetCalendar.firstDay(widget.today);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.targetDateCloseButton,
        onClose: () => Navigator.pop(context),
        middle: Text(
          l10n.targetDate,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      foot: Semantics(
        identifier: SemanticsIds.targetDateSaveButton,
        child: FilledButton(
          onPressed: () => Navigator.pop(context, _date),
          child: Text(l10n.targetDateSave),
        ),
      ),
      children: [
        TargetCalendar(
          today: widget.today,
          initial: _date,
          onChanged: (d) => setState(() => _date = d),
        ),
      ],
    );
  }
}
