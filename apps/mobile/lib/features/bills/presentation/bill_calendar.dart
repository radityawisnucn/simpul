import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/bill.dart';
import 'bill_mark.dart';

/// Days in a row, both ends in it.
typedef DaySpan = ({DateTime from, DateTime to});

/// The days of [month] from Monday, each a tile with the bills that fall on it
/// (ADR-0046): one mark, and "+2" for the rest. A tap picks a day, a drag picks
/// a span (ADR-0051).
class BillCalendar extends StatefulWidget {
  const BillCalendar({
    super.key,
    required this.month,
    required this.today,
    required this.marks,
    required this.colorOf,
    required this.picked,
    required this.onPick,
  });

  final DateTime month;
  final DateTime today;
  final List<DayMark> marks;
  final Color Function(Bill) colorOf;

  /// Null: every day.
  final DaySpan? picked;
  final ValueChanged<DaySpan?> onPick;

  @override
  State<BillCalendar> createState() => _BillCalendarState();
}

class _BillCalendarState extends State<BillCalendar> {
  static const _tile = 56.0;
  static const _gap = 4.0;

  /// The day a drag started on.
  DateTime? _anchor;

  /// The number of the day at [at] in the grid; beside the month it is none
  /// of its days.
  int _numberAt(Offset at) {
    final month = widget.month;
    final width = context.size!.width;
    final column = (at.dx / ((width + _gap) / 7)).floor().clamp(0, 6);
    final row = (at.dy / (_tile + _gap)).floor();
    return row * 7 + column + 2 - DateTime(month.year, month.month).weekday;
  }

  int get _last => DateTime(widget.month.year, widget.month.month + 1, 0).day;

  DateTime _dateOf(int number) =>
      DateTime(widget.month.year, widget.month.month, number.clamp(1, _last));

  void _start(Offset at) {
    final number = _numberAt(at);
    _anchor = null;
    // An empty cell is no day to start from.
    if (number < 1 || number > _last) return;
    final day = _anchor = _dateOf(number);
    HapticFeedback.selectionClick();
    widget.onPick((from: day, to: day));
  }

  void _move(Offset at) {
    final from = _anchor;
    if (from == null) return;
    final day = _dateOf(_numberAt(at));
    final span = day.isBefore(from)
        ? (from: day, to: from)
        : (from: from, to: day);
    if (span != widget.picked) widget.onPick(span);
  }

  void _tap(DateTime day) {
    final span = (from: day, to: day);
    widget.onPick(span == widget.picked ? null : span);
  }

  /// For a screen reader or a keyboard, which cannot drag: a second day ends
  /// the span.
  void _extend(DateTime day) {
    final now = widget.picked;
    if (now == null || now.from != now.to || now.from == day) return _tap(day);
    widget.onPick(
      day.isBefore(now.from)
          ? (from: day, to: now.to)
          : (from: now.from, to: day),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final month = widget.month, today = widget.today;
    final first = DateTime(month.year, month.month);
    final start = DateTime(month.year, month.month, 2 - first.weekday);
    final days = DateTime(month.year, month.month + 1, 0).day;
    final weeks = (first.weekday - 1 + days + 6) ~/ 7;
    final current = DateUtils.isSameMonth(month, today);

    return Shortcuts(
      // With Shift the day ends the span; without the entry it does nothing.
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.enter, shift: true):
            ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space, shift: true):
            ActivateIntent(),
      },
      child: Column(
        spacing: 4,
        children: [
          ExcludeSemantics(
            child: Row(
              spacing: 4,
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Container(
                      height: 24,
                      alignment: Alignment.center,
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        color: colors.secondaryContainer,
                      ),
                      child: Text(
                        DateFormat.E(l10n.localeName).format(
                          DateTime(start.year, start.month, start.day + i),
                        ),
                        textScaler: TextScaler.noScaling,
                        style: theme.textTheme.labelMedium!.copyWith(
                          color: current && today.weekday == i + 1
                              ? colors.onSurface
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          RawGestureDetector(
            behavior: HitTestBehavior.opaque,
            // Days answer for themselves.
            excludeFromSemantics: true,
            gestures: {
              // Sideways at once; up and down still scrolls the page.
              HorizontalDragGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                    HorizontalDragGestureRecognizer
                  >(
                    HorizontalDragGestureRecognizer.new,
                    (r) => r
                      ..dragStartBehavior = DragStartBehavior.down
                      ..onStart = ((d) => _start(d.localPosition))
                      ..onUpdate = ((d) => _move(d.localPosition)),
                  ),
              // Held first, a drag may go to any week.
              LongPressGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                    LongPressGestureRecognizer
                  >(
                    () => LongPressGestureRecognizer(
                      duration: const Duration(milliseconds: 300),
                    ),
                    (r) => r
                      ..onLongPressStart = ((d) => _start(d.localPosition))
                      ..onLongPressMoveUpdate = ((d) => _move(d.localPosition)),
                  ),
            },
            child: Column(
              spacing: _gap,
              children: [
                for (var w = 0; w < weeks; w++)
                  Row(
                    spacing: _gap,
                    children: [
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: _day(
                            context,
                            DateTime(
                              start.year,
                              start.month,
                              start.day + w * 7 + i,
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _day(BuildContext context, DateTime date) {
    if (date.month != widget.month.month) return const SizedBox(height: _tile);
    final today = widget.today, picked = widget.picked;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // What is still due shows before what is done.
    final on = [
      for (final m in widget.marks)
        if (DateUtils.isSameDay(m.on, date)) m,
    ]..sort((a, b) => (a.paid ? 1 : 0) - (b.paid ? 1 : 0));
    final late =
        date.isBefore(today) &&
        on.any((m) => !m.paid && m.bill.kind == BillKind.expense);
    final inside =
        picked != null &&
        !date.isBefore(picked.from) &&
        !date.isAfter(picked.to);
    return Semantics(
      identifier:
          '${SemanticsIds.billsDayItem}.${DateFormat('yyyy-MM-dd', 'en').format(date)}',
      container: true,
      button: true,
      selected: inside,
      label: [
        l10n.billsDayCount(
          DateFormat.MMMMd(l10n.localeName).format(date),
          on.length,
        ),
        if (on.isNotEmpty)
          [
            for (final m in on)
              m.paid ? l10n.billsPaidName(m.bill.name) : m.bill.name,
          ].join(', '),
      ].join(': '),
      hint: inside && picked.from == picked.to ? l10n.billsDayHint : null,
      excludeSemantics: true,
      onTap: () => _extend(date),
      child: Material(
        color: inside ? colors.primaryContainer : colors.secondaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: inside
              ? BorderSide(color: colors.primary, width: 1.5)
              : date == today
              ? BorderSide(color: colors.onSurface, width: 1.5)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => HardwareKeyboard.instance.isShiftPressed
              ? _extend(date)
              : _tap(date),
          child: SizedBox(
            height: _tile,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  bottom: 5,
                  child: Text(
                    '${date.day}',
                    textScaler: TextScaler.noScaling,
                    style: theme.textTheme.labelMedium!.copyWith(
                      color: on.isEmpty
                          ? colors.onSurfaceVariant
                          : colors.onSurface,
                    ),
                  ),
                ),
                if (on.isNotEmpty)
                  Positioned(
                    top: 7,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BillMark(
                          name: on.first.bill.name,
                          color: widget.colorOf(on.first.bill),
                          size: 22,
                          faded: on.first.paid,
                        ),
                        if (on.length > 1)
                          Transform.translate(
                            offset: const Offset(-5, 0),
                            child: _More(on.length - 1),
                          ),
                      ],
                    ),
                  ),
                if (late)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: CircleAvatar(
                      radius: 3,
                      backgroundColor: colors.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How many more fall on the day.
class _More extends StatelessWidget {
  const _More(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 18,
      height: 18,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.colorScheme.onSurface,
        border: Border.all(
          color: theme.colorScheme.secondaryContainer,
          width: 1.5,
        ),
      ),
      child: Text(
        '+$count',
        textScaler: TextScaler.noScaling,
        style: theme.textTheme.labelSmall!.copyWith(
          color: theme.colorScheme.surface,
          fontSize: 10,
          height: 1,
        ),
      ),
    );
  }
}

/// The twelve months of [year] with what each still asks; the way from one
/// month to another.
class BillYear extends StatelessWidget {
  const BillYear({
    super.key,
    required this.year,
    required this.today,
    required this.amountOf,
    required this.colorsOf,
    required this.onMonth,
  });

  final int year;
  final DateTime today;

  /// Null when nothing is due.
  final String? Function(DateTime month) amountOf;

  /// One colour per bill due in the month.
  final List<Color> Function(DateTime month) colorsOf;
  final ValueChanged<DateTime> onMonth;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 6,
    children: [
      for (var row = 0; row < 4; row++)
        Row(
          spacing: 6,
          children: [
            for (var i = 1; i <= 3; i++)
              Expanded(child: _month(context, DateTime(year, row * 3 + i))),
          ],
        ),
    ],
  );

  Widget _month(BuildContext context, DateTime month) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = AppLocalizations.of(context).localeName;
    final current = DateUtils.isSameMonth(month, today);
    final past = month.isBefore(today) && !current;
    final amount = past ? null : amountOf(month);
    return MergeSemantics(
      child: Semantics(
        identifier:
            '${SemanticsIds.billsMonthItem}.${DateFormat('yyyy-MM', 'en').format(month)}',
        button: !past,
        child: Material(
          color: colors.secondaryContainer.withValues(alpha: past ? 0.4 : 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: current
                ? BorderSide(color: colors.onSurface, width: 1.5)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: past ? null : () => onMonth(month),
            child: Container(
              constraints: const BoxConstraints(minHeight: 84),
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat.MMM(locale).format(month),
                    style: theme.textTheme.titleSmall!.copyWith(
                      color: past ? colors.onSurfaceVariant : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      amount ?? '-',
                      style: theme.textTheme.labelMedium!.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (amount != null)
                    Row(
                      spacing: 3,
                      children: [
                        for (final c in colorsOf(month).take(6))
                          CircleAvatar(radius: 4, backgroundColor: c),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
