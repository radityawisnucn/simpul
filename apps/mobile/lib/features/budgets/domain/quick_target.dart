import 'dart:math' as math;

import '../../money_view/money_view.dart';
import '../../record/domain/quick_entry.dart' show amountAt, normWord;
import '../../setup/domain/setup_draft.dart' show maxNameLength;
import 'goal_parts.dart';

/// What a line says about a new goal (ADR-0041). What it did not settle is
/// empty or null.
class QuickTarget {
  const QuickTarget({
    this.name = '',
    this.targetMinor,
    this.date,
    this.parts = const [],
  });

  final String name;
  final int? targetMinor;
  final DateTime? date;
  final List<GoalPart> parts;
}

const _months = [
  ['januari', 'january', 'jan'],
  ['februari', 'february', 'feb'],
  ['maret', 'march', 'mar'],
  ['april', 'apr'],
  ['mei', 'may'],
  ['juni', 'june', 'jun'],
  ['juli', 'july', 'jul'],
  ['agustus', 'august', 'agu', 'aug'],
  ['september', 'sep', 'sept'],
  ['oktober', 'october', 'okt', 'oct'],
  ['november', 'nov'],
  ['desember', 'december', 'des', 'dec'],
];

const _units = {
  'hari': (0, 1),
  'day': (0, 1),
  'days': (0, 1),
  'minggu': (0, 7),
  'week': (0, 7),
  'weeks': (0, 7),
  'bulan': (1, 0),
  'month': (1, 0),
  'months': (1, 0),
  'tahun': (12, 0),
  'year': (12, 0),
  'years': (12, 0),
};

/// Words that lead up to a date.
final _beforeDate =
    'bulan tahun tanggal tgl akhir di pada sebelum sampai untuk buat target '
            'by in on before until end of'
        .split(' ')
        .toSet();

/// Words that say "I want to save for", or join two parts.
final _leading =
    'saya aku gue gua mau ingin pengen pengin nabung menabung bikin buat untuk '
            'target dan terus lalu sama plus '
            'i want to save for a an the my and then'
        .split(' ')
        .toSet();

final _trailing =
    'sebesar seharga sekitar total totalnya dan buat untuk itu '
            'about around for and is'
        .split(' ')
        .toSet();

/// What a part of a goal tends to start with: speech has no punctuation to
/// tell "liburan ke Bali" from "tiket".
final _partWords =
    'tiket ticket tickets pesawat flight flights kereta train hotel penginapan '
            'lodging villa makan food jajan transport sewa bensin visa '
            'souvenir dp'
        .split(' ')
        .toSet();

DateTime _lastOf(int year, int month) => DateTime(year, month + 1, 0);

DateTime _addMonths(DateTime d, int months) {
  final last = _lastOf(d.year, d.month + months);
  return DateTime(last.year, last.month, math.min(d.day, last.day));
}

/// The first date in [words]; marks its words in [used].
DateTime? _date(List<String> words, List<bool> used, DateTime today) {
  String at(int i) => i >= 0 && i < words.length ? words[i] : '';

  DateTime take(int from, int to, DateTime date) {
    var start = from;
    while (_beforeDate.contains(at(start - 1))) {
      start--;
    }
    used.fillRange(start, to, true);
    return date;
  }

  for (var i = 0; i < words.length; i++) {
    final (w, next) = (words[i], at(i + 1));
    final month = _months.indexWhere((names) => names.contains(w)) + 1;
    if (month > 0) {
      final day = int.tryParse(at(i - 1));
      final hasDay = day != null && day >= 1 && day <= 31;
      final year = RegExp(r'^20\d\d$').hasMatch(next) ? int.parse(next) : null;
      DateTime on(int y) {
        final last = _lastOf(y, month);
        return hasDay ? DateTime(y, month, math.min(day, last.day)) : last;
      }

      final soon = on(today.year);
      return take(
        hasDay ? i - 1 : i,
        year == null ? i + 1 : i + 2,
        year != null
            ? on(year)
            : (soon.isAfter(today) ? soon : on(today.year + 1)),
      );
    }
    final (n, unitAt) = switch (w) {
      'sebulan' || 'setahun' || 'seminggu' => (1, i),
      _ => (int.tryParse(w), i + 1),
    };
    final unit = _units[unitAt == i ? w.substring(2) : next];
    if (n != null && n > 0 && n <= 600 && unit != null) {
      final after = at(unitAt + 1);
      final ago = const {'lagi', 'later'}.contains(after);
      final within = const {'dalam', 'in', 'within'}.contains(at(i - 1));
      if (ago || within) {
        final (months, days) = unit;
        final day = _addMonths(today, months * n);
        return take(
          within ? i - 1 : i,
          ago ? unitAt + 2 : unitAt + 1,
          DateTime(day.year, day.month, day.day + days * n),
        );
      }
    }
    final date = switch ((w, next)) {
      ('bulan', 'depan') ||
      ('next', 'month') => _lastOf(today.year, today.month + 1),
      ('tahun', 'depan') ||
      ('next', 'year') => DateTime(today.year + 1, 12, 31),
      ('akhir', 'tahun') when !RegExp(r'^\d').hasMatch(at(i + 2)) => DateTime(
        today.year,
        12,
        31,
      ),
      ('tahun', final y) when RegExp(r'^20\d\d$').hasMatch(y) => DateTime(
        int.parse(y),
        12,
        31,
      ),
      _ => null,
    };
    if (date != null) return take(i, i + 2, date);
  }
  return null;
}

String _name(List<String> raw) {
  final words = [...raw];
  while (words.isNotEmpty && _leading.contains(normWord(words.first))) {
    words.removeAt(0);
  }
  while (words.isNotEmpty && _trailing.contains(normWord(words.last))) {
    words.removeLast();
  }
  final text = words
      .join(' ')
      .replaceAll(RegExp(r'^[\s,;:.\-]+|[\s,;:.\-]+$'), '');
  if (text.isEmpty) return '';
  final short = text.length > maxNameLength
      ? text.substring(0, maxNameLength).trimRight()
      : text;
  return short[0].toUpperCase() + short.substring(1);
}

/// Reads one line about a new goal: "Liburan Bali: tiket 2 juta, hotel 3 juta,
/// Juni 2027". Works without the punctuation, as speech comes.
/// [exponent] is the currency's (IDR 0, USD 2).
// shortcut: words and figures only, "lima juta" is not read. Recognisers write
// figures; add number words when one does not.
QuickTarget parseQuickTarget(
  String line, {
  required DateTime today,
  int exponent = 0,
}) {
  final raw = [
    for (final w in line.split(RegExp(r'\s+')))
      if (normWord(w).isNotEmpty) w,
  ];
  final words = [for (final w in raw) normWord(w)];
  final used = List.filled(raw.length, false);
  final date = _date(words, used, today);

  String? goal;
  final found = <({List<String> name, int minor})>[];
  var name = <String>[];
  var amountEnd = -1;
  final million = 1000000 * math.pow(10, exponent).toInt();
  for (var i = 0; i < raw.length;) {
    if (used[i]) {
      i++;
      continue;
    }
    final amount = amountAt(words, used, i, exponent);
    // "2027" and "4 orang" are not rupiah.
    if (amount != null &&
        (exponent > 0 || amount.minor >= 10000 || amount.length > 1)) {
      final last = found.lastOrNull;
      if (last != null &&
          amountEnd == i &&
          last.minor % million == 0 &&
          amount.minor < million) {
        found.last = (name: last.name, minor: last.minor + amount.minor);
      } else {
        found.add((name: name, minor: amount.minor));
      }
      name = [];
      amountEnd = i += amount.length;
      continue;
    }
    name.add(raw[i]);
    if (raw[i].endsWith(':') && goal == null && found.isEmpty) {
      goal = _name(name);
      name = [];
    }
    i++;
  }

  QuickTarget result(String goal, int? target, List<GoalPart> parts) {
    final sum = partsTotal(parts);
    return QuickTarget(
      name: goal,
      targetMinor: parts.isEmpty ? target : math.max(target ?? 0, sum),
      date: date != null && date.isAfter(today) ? date : null,
      parts: parts.take(maxGoalParts).toList(),
    );
  }

  final rest = _name(name);
  if (found.isEmpty) return result(goal ?? rest, null, const []);
  var parts = [
    for (final f in found)
      (name: _name(f.name), amountMinor: f.minor, paid: false),
  ];
  int? target;
  if (goal != null) {
    if (parts.first.name.isEmpty) target = parts.removeAt(0).amountMinor;
  } else if (parts.length == 1) {
    final whole = [...found.first.name, ...name];
    return result(_name(whole), parts.first.amountMinor, const []);
  } else if (name.isNotEmpty &&
      const {'buat', 'untuk', 'for'}.contains(normWord(name.first))) {
    return result(rest, null, parts);
  } else {
    final first = parts.first.name.split(' ');
    final at = first.indexWhere((w) => _partWords.contains(normWord(w)));
    if (at >= 0) {
      goal = first.take(at).join(' ');
      parts[0] = (
        name: _name(first.sublist(at)),
        amountMinor: parts.first.amountMinor,
        paid: false,
      );
    } else {
      goal = parts.first.name;
      if (parts.first.amountMinor >= partsTotal(parts.sublist(1))) {
        target = parts.first.amountMinor;
        parts = parts.sublist(1);
      }
    }
  }
  return result(goal, target, [
    ...parts,
    if (rest.isNotEmpty) (name: rest, amountMinor: 0, paid: false),
  ]);
}
