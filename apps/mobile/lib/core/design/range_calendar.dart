import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/gen/app_localizations.dart';
import 'row_card.dart';

/// A month to pick a span of days from: the first tap starts it, the second
/// ends it, in either order. Nothing after [last] can be picked.
class RangeCalendar extends StatefulWidget {
  const RangeCalendar({
    super.key,
    required this.idPrefix,
    required this.start,
    required this.end,
    required this.last,
    required this.onChanged,
    this.first,
    this.steady = false,
  });

  /// Days are `<idPrefix>.yyyy-MM-dd`, the arrows `.prev` and `.next`.
  final String idPrefix;
  final DateTime start;

  /// Null while only the first day is picked.
  final DateTime? end;
  final DateTime last;

  /// Null: any day back.
  final DateTime? first;

  /// Always as tall as the longest month.
  final bool steady;
  final void Function(DateTime start, DateTime? end) onChanged;

  @override
  State<RangeCalendar> createState() => _RangeCalendarState();
}

class _RangeCalendarState extends State<RangeCalendar> {
  late var _month = _monthOf(widget.end ?? widget.start);

  /// The months of a year in place of the days, for a day far away.
  var _far = false;

  static DateTime _monthOf(DateTime d) => DateTime(d.year, d.month);

  @override
  void didUpdateWidget(RangeCalendar old) {
    super.didUpdateWidget(old);
    // A shortcut moved the span: show where it ends.
    if (widget.end != null && old.end != widget.end) {
      _month = _monthOf(widget.end!);
    }
  }

  void _tap(DateTime day) {
    if (widget.end != null) return widget.onChanged(day, null);
    day.isBefore(widget.start)
        ? widget.onChanged(day, widget.start)
        : widget.onChanged(widget.start, day);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = l10n.localeName;
    final from = DateTime(_month.year, _month.month, 2 - _month.weekday);
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final weeks = widget.steady ? 6 : (_month.weekday - 1 + days + 6) ~/ 7;
    final first = widget.first;

    // Whether any day of the month at [m] can be picked.
    bool open(DateTime m) =>
        !m.isAfter(widget.last) &&
        (first == null || !DateTime(m.year, m.month + 1, 0).isBefore(first));

    Widget arrow(String id, IconData icon, String tip, int by) {
      var to = DateTime(_month.year, _month.month + by);
      if (_far) {
        // The month nearest to the same one a year on.
        to = DateTime(_month.year + by, _month.month);
        if (to.isAfter(widget.last)) to = _monthOf(widget.last);
        if (first != null && to.isBefore(first)) to = _monthOf(first);
        // No other year that way: past the end, so the arrow is off.
        if (to.year == _month.year) to = DateTime(widget.last.year + 1);
      }
      return Semantics(
        identifier: '${widget.idPrefix}.$id',
        child: IconButton(
          icon: Icon(icon),
          tooltip: tip,
          onPressed: open(to) ? () => setState(() => _month = to) : null,
        ),
      );
    }

    final name = (_far ? DateFormat.y(locale) : DateFormat.yMMMM(locale))
        .format(_month);

    return Column(
      children: [
        Row(
          children: [
            arrow(
              'prev',
              Icons.chevron_left,
              _far ? l10n.calendarPrevYear : l10n.billsPrevMonth,
              -1,
            ),
            Expanded(
              child: Semantics(
                identifier: '${widget.idPrefix}.months',
                expanded: _far,
                child: TextButton.icon(
                  iconAlignment: IconAlignment.end,
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.onSurface,
                    textStyle: theme.textTheme.titleMedium,
                  ),
                  icon: Icon(
                    _far ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                  ),
                  onPressed: () => setState(() => _far = !_far),
                  label: Text(name),
                ),
              ),
            ),
            arrow(
              'next',
              Icons.chevron_right,
              _far ? l10n.calendarNextYear : l10n.billsNextMonth,
              1,
            ),
          ],
        ),
        if (_far)
          _months(theme, locale, open)
        else ...[
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Text(
                      DateFormat.E(
                        locale,
                      ).format(DateTime(from.year, from.month, from.day + i)),
                      textAlign: TextAlign.center,
                      textScaler: TextScaler.noScaling,
                      style: theme.textTheme.labelSmall!.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          for (var w = 0; w < weeks; w++)
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: _day(
                      theme,
                      locale,
                      DateTime(from.year, from.month, from.day + w * 7 + i),
                    ),
                  ),
              ],
            ),
        ],
      ],
    );
  }

  Widget _months(ThemeData theme, String locale, bool Function(DateTime) open) {
    final colors = theme.colorScheme;
    Widget month(DateTime m) {
      final on = m == _month;
      void pick() => setState(() {
        _month = m;
        _far = false;
      });
      return Semantics(
        identifier:
            '${widget.idPrefix}.${DateFormat('yyyy-MM', 'en').format(m)}',
        button: true,
        enabled: open(m),
        selected: on,
        label: DateFormat.yMMMM(locale).format(m),
        excludeSemantics: true,
        onTap: open(m) ? pick : null,
        child: Material(
          color: on ? colors.onSurface : Colors.transparent,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: open(m) ? pick : null,
            child: SizedBox(
              height: 48,
              child: Center(
                child: Text(
                  DateFormat.MMM(locale).format(m),
                  textScaler: TextScaler.noScaling,
                  style: theme.textTheme.labelLarge!.copyWith(
                    color: on
                        ? colors.surface
                        : open(m)
                        ? colors.onSurface
                        : colors.outlineVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var row = 0; row < 4; row++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                for (var i = 1; i <= 3; i++)
                  Expanded(child: month(DateTime(_month.year, row * 3 + i))),
              ],
            ),
          ),
      ],
    );
  }

  Widget _day(ThemeData theme, String locale, DateTime day) {
    const height = 44.0;
    if (day.month != _month.month) return const SizedBox(height: height);
    final colors = theme.colorScheme;
    final start = widget.start, end = widget.end ?? widget.start;
    final first = day == start, last = day == end;
    final inside = !day.isBefore(start) && !day.isAfter(end);
    final edge = first || last;
    final off =
        day.isAfter(widget.last) ||
        (widget.first != null && day.isBefore(widget.first!));
    // The band runs through the row and is round where the span or week ends.
    Radius round(bool at) => Radius.circular(at ? height / 2 : 0);
    return Semantics(
      identifier:
          '${widget.idPrefix}.${DateFormat('yyyy-MM-dd', 'en').format(day)}',
      button: true,
      enabled: !off,
      selected: inside,
      label: DateFormat.yMMMMd(locale).format(day),
      excludeSemantics: true,
      onTap: off ? null : () => _tap(day),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: inside ? colors.secondaryContainer : null,
            borderRadius: BorderRadius.horizontal(
              left: round(first || day.weekday == DateTime.monday),
              right: round(last || day.weekday == DateTime.sunday),
            ),
          ),
          child: SizedBox(
            height: height - 4,
            child: Material(
              color: edge ? colors.onSurface : Colors.transparent,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: off ? null : () => _tap(day),
                child: Center(
                  child: Text(
                    '${day.day}',
                    textScaler: TextScaler.noScaling,
                    style: theme.textTheme.labelLarge!.copyWith(
                      color: edge
                          ? colors.surface
                          : off
                          ? colors.outlineVariant
                          : colors.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The same month to pick one day from.
class DayCalendar extends StatelessWidget {
  const DayCalendar({
    super.key,
    required this.idPrefix,
    required this.day,
    required this.first,
    required this.last,
    required this.onPick,
  });

  final String idPrefix;
  final DateTime day;
  final DateTime first;
  final DateTime last;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    final at = DateUtils.dateOnly(day);
    return RangeCalendar(
      idPrefix: idPrefix,
      // A finished span of one day: every tap starts over.
      start: at,
      end: at,
      first: first,
      last: last,
      steady: true,
      onChanged: (day, _) => onPick(day),
    );
  }
}

/// A form row with a day that opens its calendar right under it, not in a
/// dialog (ADR-0050).
class DayRow extends StatefulWidget {
  const DayRow({
    super.key,
    required this.id,
    required this.dayPrefix,
    required this.label,
    required this.day,
    required this.first,
    required this.last,
    required this.onPick,
    this.empty,
    this.opensAt,
  });

  final String id;

  /// See [RangeCalendar.idPrefix].
  final String dayPrefix;
  final String label;

  /// Null shows [empty], and the calendar opens on [opensAt].
  final DateTime? day;
  final String? empty;
  final DateTime? opensAt;
  final DateTime first;
  final DateTime last;
  final ValueChanged<DateTime> onPick;

  @override
  State<DayRow> createState() => _DayRowState();
}

class _DayRowState extends State<DayRow> {
  static const _time = Duration(milliseconds: 220);

  var _open = false;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context).localeName;
    return SimpulCard(
      child: AnimatedSize(
        duration: _time,
        // Only now is it known how far the calendar reaches.
        onEnd: () {
          if (!_open) return;
          Scrollable.ensureVisible(
            context,
            duration: _time,
            curve: Curves.easeOutCubic,
            alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          );
        },
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NavRow(
              id: widget.id,
              label: widget.label,
              value: switch (widget.day) {
                null => widget.empty,
                final day => DateFormat.yMMMMd(locale).format(day),
              },
              open: _open,
              onTap: () {
                FocusManager.instance.primaryFocus?.unfocus();
                setState(() => _open = !_open);
              },
            ),
            if (_open)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                child: DayCalendar(
                  idPrefix: widget.dayPrefix,
                  day: widget.day ?? widget.opensAt ?? widget.first,
                  first: widget.first,
                  last: widget.last,
                  onPick: widget.onPick,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
