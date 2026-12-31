import '../../../core/calc.dart';
import '../../setup/domain/money.dart';

/// Something a quick line can name: an account, Budget or category, by any of
/// [names]. [exponent] is the currency's, for accounts (IDR 0, USD 2).
class QuickCandidate {
  const QuickCandidate(this.names, {this.exponent = 0, this.group});

  final List<String> names;
  final int exponent;

  /// Candidates a name may well mean together, like the Pockets of a Wallet:
  /// the first of them is meant then. Null is one apart from all others.
  final String? group;
}

/// What a quick line says (BR-47). A field the line did not settle is null;
/// [account], [budget] and [category] are indexes into the lists given.
class QuickEntry {
  const QuickEntry({
    this.amountMinor,
    this.sum,
    this.account,
    this.budget,
    this.category,
    this.daysAgo,
    this.note = '',
    this.marks = const [],
  });

  final int? amountMinor;

  /// How [amountMinor] was worked out, as the keypad writes it ("25000×4");
  /// null when it was said as it is, or in a currency with cents.
  final String? sum;
  final int? account;
  final int? budget;
  final int? category;

  /// 0 for today, 1 for yesterday.
  final int? daysAgo;
  final String note;

  /// The parts of the line that were understood, in order: from, to.
  final List<(int, int)> marks;

  /// How much of the line became a field, to tell a better reading of what
  /// was said from a worse one.
  int get fields => [
    amountMinor,
    amountMinor,
    account,
    budget,
    category,
    daysAgo,
  ].nonNulls.length;
}

final _edges = RegExp(r'^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$', unicode: true);
String normWord(String w) => w.toLowerCase().replaceAll(_edges, '');

final _inner = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// The candidate with the most of its names in [words], skipping [used] words,
/// and marks those words used. A space in a name or out of it is no
/// difference: "go pay" is GoPay. Another candidate may only match words the
/// winner has too ("bca" inside "bca belanja"); any other overlap, tie or
/// second match is ambiguous: null, nothing marked.
({int index, Set<int> at})? _pick(
  List<String> words,
  List<bool> used,
  List<QuickCandidate> candidates,
) {
  final found = <int, Set<int>>{};
  for (var i = 0; i < candidates.length; i++) {
    for (final name in candidates[i].names) {
      final whole = name.toLowerCase().replaceAll(_inner, '');
      if (whole.isEmpty) continue;
      next:
      for (var j = 0; j < words.length; j++) {
        var said = '';
        for (var k = j; k < words.length && said.length < whole.length; k++) {
          if (used[k]) break;
          said += words[k].replaceAll(_inner, '');
          if (said == whole) {
            found.putIfAbsent(i, () => {}).addAll([
              for (var n = j; n <= k; n++) n,
            ]);
            break next;
          }
        }
      }
    }
  }
  if (found.isEmpty) return null;
  int chars(Set<int> at) => at.fold(0, (n, i) => n + words[i].length);
  final win = found.entries.reduce(
    (a, b) => chars(b.value) > chars(a.value) ? b : a,
  );
  final group = candidates[win.key].group;
  final clear = found.entries.every(
    (e) =>
        e.key == win.key ||
        win.value.containsAll(e.value) &&
            (chars(e.value) < chars(win.value) ||
                group != null && candidates[e.key].group == group),
  );
  if (!clear) return null;
  for (final i in win.value) {
    used[i] = true;
  }
  return (index: win.key, at: win.value);
}

const _thousand = 'k|rb|ribu|ribuan|thousand';
const _million = 'jt|juta|million|mio';
final _figureToken = RegExp(
  '^(rp\\.?)?(\\d+(?:[.,]\\d+)*)($_thousand|$_million)?\$',
);
final _grouped = RegExp(r'^\d{1,3}([.,]\d{3})+$');
final _decimal = RegExp(r'^(\d+)[.,](\d+)$');

/// What a word multiplies the figure before it by.
final _units = {
  for (final w in _thousand.split('|')) w: 1000,
  for (final w in _million.split('|')) w: 1000000,
};

const _ones = {
  'satu': 1, 'dua': 2, 'tiga': 3, 'empat': 4, 'lima': 5, 'enam': 6, //
  'tujuh': 7, 'delapan': 8, 'sembilan': 9, 'sepuluh': 10, 'sebelas': 11,
  'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5, 'six': 6,
  'seven': 7, 'eight': 8, 'nine': 9, 'ten': 10, 'eleven': 11, 'twelve': 12,
  'thirteen': 13, 'fourteen': 14, 'fifteen': 15, 'sixteen': 16,
  'seventeen': 17, 'eighteen': 18, 'nineteen': 19, 'twenty': 20,
  'thirty': 30, 'forty': 40, 'fifty': 50, 'sixty': 60, 'seventy': 70,
  'eighty': 80, 'ninety': 90,
};

/// How many share it: "dibagi bertiga".
const _people = {
  'berdua': 2,
  'bertiga': 3,
  'berempat': 4,
  'berlima': 5,
  'berenam': 6,
};
const _slang = {
  'gopek': 500,
  'seceng': 1000,
  'goceng': 5000,
  'ceban': 10000,
  'noban': 20000,
  'goban': 50000,
};

/// A figure in digits, a plain decimal: `25.000` is 25000, `1,5` is 1.5.
String? _digits(String number) {
  if (_grouped.hasMatch(number)) return number.replaceAll(RegExp('[.,]'), '');
  if (_decimal.firstMatch(number) case final d?) return '${d[1]}.${d[2]}';
  return RegExp(r'^\d+$').hasMatch(number) ? number : null;
}

/// A number under a thousand in words: "seratus dua puluh", "twenty five".
({int value, int length})? _small(List<String> words, List<bool> used, int i) {
  var hundreds = 0;
  var small = 0;
  var at = i;
  for (; at < words.length && !used[at]; at++) {
    final w = words[at];
    if (_ones[w] case final n?) {
      // "twenty five" goes on, "dua lima" does not.
      if (small % 10 != 0 || small > 0 && n >= 10) break;
      small += n;
    } else if (w == 'belas' && small > 0 && small < 10) {
      small += 10;
    } else if (w == 'puluh' && small > 0 && small < 10) {
      small *= 10;
    } else if (w == 'seratus' && hundreds + small == 0) {
      hundreds = 100;
    } else if ((w == 'ratus' || w == 'hundred') &&
        hundreds == 0 &&
        small > 0 &&
        small < 10) {
      (hundreds, small) = (small * 100, 0);
    } else if (w == 'and' &&
        hundreds > 0 &&
        small == 0 &&
        _ones.containsKey(words.elementAtOrNull(at + 1))) {
      continue;
    } else {
      break;
    }
  }
  final value = hundreds + small;
  return value == 0 ? null : (value: value, length: at - i);
}

/// The number that starts at word [i], in digits, words or both, as a plain
/// decimal: "25k", "Rp 25.000", "1 juta 500 ribu", "satu setengah juta",
/// "ceban". [spoken] is one without a digit in it.
({String figure, int length, bool spoken})? _number(
  List<String> words,
  List<bool> used,
  int i,
) {
  String? at(int i) =>
      i < words.length && !used[i] && words[i].isNotEmpty ? words[i] : null;
  final first = at(i);
  if (first == null) return null;
  if (_slang[first] case final v?) {
    return (figure: '$v', length: 1, spoken: true);
  }
  final parts = <String>[];
  var spoken = true;
  var end = i;
  // Every part is of a smaller unit than the one before: "25k 30k" is two.
  var below = 1 << 40;
  while (true) {
    var j = end;
    if (j == i && RegExp(r'^rp\.?$').hasMatch(first)) j++;
    final w = at(j);
    if (w == null) break;
    String? figure;
    int? unit;
    var said = true;
    if (w == 'seribu' || w == 'sejuta') {
      (figure, unit) = ('1', w == 'seribu' ? 1000 : 1000000);
      j++;
    } else if (_figureToken.firstMatch(w) case final m?) {
      figure = _digits(m[2]!);
      unit = _units[m[3]];
      if (figure == null) break;
      said = false;
      j++;
    } else if (_small(words, used, j) case final n?) {
      figure = '${n.value}';
      j += n.length;
      if (const {'koma', 'point'}.contains(at(j))) {
        final tenth = _ones[at(j + 1)] ?? int.tryParse(at(j + 1) ?? '');
        if (tenth == null || tenth > 9) break;
        figure = '$figure.$tenth';
        j += 2;
      }
    }
    if (unit == null) {
      // "Setengah" is of the unit after it.
      final half = at(j) == 'setengah';
      unit = _units[at(half ? j + 1 : j)];
      if (half && unit != null) {
        figure = '${figure ?? 0}.5';
        j += 2;
      } else if (unit != null && figure != null) {
        j++;
      } else {
        unit = null;
      }
    }
    if (figure == null) break;
    // "25 ribu 500" goes on, "25rb 2" is about two of something.
    final rest = parts.isNotEmpty && unit == null;
    final whole = figure.split('.');
    if (rest && (whole.length > 1 || whole.first.length != 3)) break;
    if ((unit ?? 1) >= below) break;
    parts.add('$figure×${unit ?? 1}');
    spoken = spoken && said;
    end = j;
    if (unit == null || unit == 1) break;
    below = unit;
  }
  if (parts.isEmpty) return null;
  final sum = parts.join('+');
  // As many digits as were given: nothing is rounded.
  final decimals = sum.contains('.') ? sum.length : 0;
  return (
    figure: plainUnits(calculate(sum, decimals: decimals)!, decimals),
    length: end - i,
    spoken: spoken,
  );
}

/// [figure] in minor units; null when it is not a whole number of them, not
/// more than nothing, or too much.
int? _minor(String figure, int exponent) {
  final extra = figure.contains('.') ? figure.length : 0;
  final units = calculate(figure, decimals: exponent + extra)!;
  final one = BigInt.from(10).pow(extra);
  return units % one == BigInt.zero ? _fits(units ~/ one) : null;
}

int? _fits(BigInt minor) =>
    minor <= BigInt.zero || minor > BigInt.from(maxAmountMinor)
    ? null
    : minor.toInt();

/// Three digits and more are money; less may be a number of things.
bool _large(String figure) => figure.split('.').first.length >= 3;

/// The amount that starts at word [i], and how many words it takes. One in
/// words alone has to be money: "makan satu porsi" has none.
({int minor, int length})? amountAt(
  List<String> words,
  List<bool> used,
  int i,
  int exponent,
) {
  final n = _number(words, used, i);
  if (n == null || n.spoken && !_large(n.figure)) return null;
  final minor = _minor(n.figure, exponent);
  return minor == null ? null : (minor: minor, length: n.length);
}

const _operators = {
  '×': '×', 'x': '×', '*': '×', 'kali': '×', 'dikali': '×', //
  'dikalikan': '×', 'times': '×',
  '÷': '÷', '/': '÷', 'bagi': '÷', 'dibagi': '÷',
  'divided': '÷', 'split': '÷', 'patungan': '÷',
  '+': '+', 'plus': '+', 'tambah': '+', 'ditambah': '+',
  '-': '−', '−': '−', 'minus': '−', 'kurang': '−', 'dikurangi': '−',
};

/// A sum from word [i]: figures with signs or words between them. One of them
/// has to be money, so "24/7" is none.
({int minor, String keys, bool plain, int length})? _sumAt(
  List<({String raw, String word})> all,
  List<bool> used,
  int i,
  int exponent,
) {
  final words = [for (final t in all) t.word];
  ({String figure, int length, bool money})? operand(int i) {
    if (i < words.length && !used[i] && _people.containsKey(words[i])) {
      return (figure: '${_people[words[i]]}', length: 1, money: false);
    }
    final n = _number(words, used, i);
    return n == null
        ? null
        : (
            figure: n.figure,
            length: n.length,
            money: _large(n.figure) || exponent > 0,
          );
  }

  final first = operand(i);
  if (first == null) return null;
  var last = first;
  var keys = first.figure;
  var money = first.money;
  var end = i + first.length;
  var signs = 0;
  while (end < words.length && !used[end]) {
    // A sign has no letters or digits left once its edges are off.
    final sign = _operators[words[end]] ?? _operators[all[end].raw];
    if (sign == null) break;
    var at = end + 1;
    if (at < words.length &&
        const {'by', 'with', 'dengan'}.contains(words[at])) {
      at++;
    }
    final next = operand(at);
    if (next == null) break;
    // A number of things multiplies money, it is not added to it: "iphone 15
    // plus 15jt", "25rb tambah 2 telur".
    final adds = sign == '+' || sign == '−';
    if (adds && !(last.money && next.money)) break;
    final longer = '$keys$sign${next.figure}';
    final value = calculate(longer, decimals: exponent);
    if (value == null || _fits(value) == null) break;
    (keys, money, end) = (longer, money || next.money, at + next.length);
    last = next;
    signs++;
  }
  if (signs == 0 || !money || keys == '24÷7') return null;
  final minor = _fits(calculate(keys, decimals: exponent)!);
  if (minor == null) return null;
  return (
    minor: minor,
    keys: keys,
    plain: exponent == 0 && !keys.contains('.'),
    length: end - i,
  );
}

/// The names of the months, in order, as they are said and shortened.
const monthNames = [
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

const _weekdays = [
  ['senin', 'monday'],
  ['selasa', 'tuesday'],
  ['rabu', 'wednesday'],
  ['kamis', 'thursday'],
  ['jumat', "jum'at", 'friday'],
  ['sabtu', 'saturday'],
  ['ahad', 'sunday'],
];

const _phrases = [
  ('day before yesterday', 2),
  ('kemarin lusa', 2),
  ('lusa kemarin', 2),
  ('kemarin dulu', 2),
  ('minggu lalu', 7),
  ('seminggu lalu', 7),
  ('seminggu yang lalu', 7),
  ('a week ago', 7),
  ('last week', 7),
  ('tadi malam', 1),
  ('last night', 1),
  ('kemarin', 1),
  ('kemaren', 1),
  ('yesterday', 1),
  ('hari ini', 0),
  ('today', 0),
  ('barusan', 0),
];

final _year = RegExp(r'^20\d\d$');

/// How many days back the line says it was, and the words that say so.
({int days, int from, int to})? _day(List<String> words, DateTime today) {
  String at(int i) => i < 0 ? '' : words.elementAtOrNull(i) ?? '';
  int? back(DateTime day) {
    final days = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
    return days < 0 ? null : days;
  }

  for (var i = 0; i < words.length; i++) {
    for (final (phrase, days) in _phrases) {
      final said = phrase.split(' ');
      if (i + said.length <= words.length &&
          words.sublist(i, i + said.length).join(' ') == phrase) {
        return (days: days, from: i, to: i + said.length);
      }
    }
    final w = words[i];
    final n = int.tryParse(w) ?? _ones[w];
    final unit = switch (at(i + 1)) {
      'hari' || 'day' || 'days' => 1,
      'minggu' || 'week' || 'weeks' => 7,
      _ => null,
    };
    if (n != null && n < 100 && unit != null) {
      final ago = at(i + 2) == 'yang' ? i + 3 : i + 2;
      if (const {'lalu', 'ago'}.contains(at(ago))) {
        return (days: n * unit, from: i, to: ago + 1);
      }
    }

    // A weekday is the last one there was. "Minggu" alone is also a week.
    final weekday = w == 'minggu' && at(i - 1) == 'hari'
        ? 7
        : _weekdays.indexWhere((names) => names.contains(w)) + 1;
    if (weekday > 0) {
      final days = (today.weekday - weekday) % 7;
      final ago = at(i + 1) == 'lalu';
      return (
        // "Kamis lalu" on a Thursday is the one before.
        days: days == 0 && (ago || at(i - 1) == 'last') ? 7 : days,
        from: i,
        to: ago ? i + 2 : i + 1,
      );
    }

    // "28 des 2026", "dec 28", "tanggal 28", "tanggal 28/12", "the 28th".
    int? dayOf(String w) {
      final d = RegExp(r'^(\d{1,2})(?:st|nd|rd|th)?$').firstMatch(w);
      final n = d == null ? null : int.parse(d[1]!);
      return n == null || n < 1 || n > 31 ? null : n;
    }

    int monthOf(String w) =>
        monthNames.indexWhere((names) => names.contains(w)) + 1;
    final dated =
        const {'tanggal', 'tgl'}.contains(at(i - 1)) ||
        w.endsWith('th') && int.tryParse(w.substring(0, w.length - 2)) != null;
    var day = dayOf(w);
    var month = 0;
    var to = i + 1;
    if (day != null) {
      month = monthOf(at(i + 1));
      if (month > 0) {
        to++;
      } else if (dated && at(i + 1).isEmpty && dayOf(at(i + 2)) != null) {
        // The sign between them has no letters: it is an empty word.
        month = int.parse(at(i + 2));
        to = i + 3;
        // "28/12/2026": the year is behind a sign of its own.
        if (at(to).isEmpty && _year.hasMatch(at(to + 1))) to++;
      } else if (!dated) {
        day = null;
      }
    } else if (monthOf(w) > 0 &&
        dayOf(at(i + 1)) != null &&
        // "Mei 1 juta" is about money.
        !_units.containsKey(at(i + 2)) &&
        at(i + 2) != 'setengah') {
      (day, month, to) = (dayOf(at(i + 1)), monthOf(w), i + 2);
    }
    if (day == null || month > 12) continue;
    DateTime? on(int year, int month) {
      final d = DateTime(year, month, day!);
      return d.day == day ? d : null;
    }

    final year = _year.hasMatch(at(to)) ? int.parse(at(to)) : null;
    if (month > 0 && year != null) to++;
    final when = month == 0
        ? [on(today.year, today.month), on(today.year, today.month - 1)]
        : [
            on(year ?? today.year, month),
            if (year == null) on(today.year - 1, month),
          ];
    for (final d in when.nonNulls) {
      if (back(d) case final days?) return (days: days, from: i, to: to);
    }
  }
  return null;
}

/// Words that lead up to a name or a day and mean nothing without it.
final _lead =
    'pakai pake lewat via dari di dengan dgn with using from by ke masuk '
            'masukin into in to for untuk buat budget anggaran kategori '
            'category on the pada tanggal tgl hari last under wallet dompet '
            'account rekening itu'
        .split(' ')
        .toSet();
final _leadAmount =
    'seharga harga sebesar total totalnya sejumlah cost costs for'
        .split(' ')
        .toSet();
const _currencies = {
  'rupiah',
  'perak',
  'idr',
  'dolar',
  'dollar',
  'dollars',
  'usd',
};

/// Talk around a note, dropped at its ends.
final _talk =
    'oh eh hmm um uh ya yah terus trus lalu habis abis itu dan jadi tadi and '
            'then so'
        .split(' ')
        .toSet();

/// A figure with a sign stuck to it: "25rbx4", "300k/3", "x4".
final _glued = RegExp(
  '[x×*/÷+](?=\\d)|(?<=\\d(?:$_thousand|$_million)?)[x×*/÷+](?=\\d|\$)',
  caseSensitive: false,
);
final _figures = RegExp(r'^[x×*]?\d.*$', caseSensitive: false);

/// Reads one line (BR-47): "kopi 25k gopay kemarin". Words nothing claimed
/// become the note, in order. [fallbackExponent] is the exponent of the
/// account the form already has, for a line that names none; [today] is what
/// days are counted back from.
QuickEntry parseQuickEntry(
  String line, {
  List<QuickCandidate> accounts = const [],
  List<QuickCandidate> budgets = const [],
  List<QuickCandidate> categories = const [],
  int fallbackExponent = 0,
  // False where the form cannot set a day, so the word is not lost.
  bool dates = true,
  DateTime? today,
}) {
  final tokens = <({String raw, String word, int from, int to})>[];
  var start = line.length - line.trimLeft().length;
  var end = line.indexOf(RegExp(r'[\r\n]'), start);
  if (end < 0) end = line.length;
  void token(int from, int to) {
    if (from == to) return;
    final raw = line.substring(from, to);
    // A percentage is no amount.
    final word = raw.contains('%') ? raw : normWord(raw);
    tokens.add((raw: raw, word: word, from: from, to: to));
  }

  for (final m in RegExp(r'\S+').allMatches(line.substring(start, end))) {
    final word = m[0]!;
    var from = start + m.start;
    if (_figures.hasMatch(word)) {
      for (final s in _glued.allMatches(word)) {
        token(from, start + m.start + s.start);
        token(start + m.start + s.start, start + m.start + s.end);
        from = start + m.start + s.end;
      }
    }
    token(from, start + m.end);
  }
  final words = [for (final t in tokens) t.word];
  final all = [for (final t in tokens) (raw: t.raw, word: t.word)];
  final used = List.filled(tokens.length, false);
  final claimed = List.filled(tokens.length, false);
  void claim(Iterable<int> at, Set<String> lead) {
    for (final i in at) {
      used[i] = claimed[i] = true;
    }
    var i = at.reduce((a, b) => a < b ? a : b) - 1;
    while (i >= 0 && !used[i] && lead.contains(words[i])) {
      used[i--] = true;
    }
  }

  final day = dates ? _day(words, today ?? DateTime.now()) : null;
  if (day != null) claim([for (var i = day.from; i < day.to; i++) i], _lead);
  int? named(List<QuickCandidate> candidates) {
    final p = _pick(words, used, candidates);
    if (p != null) claim(p.at, _lead);
    return p?.index;
  }

  final account = named(accounts);
  final budget = named(budgets);
  final category = named(categories);

  final exponent = account == null
      ? fallbackExponent
      : accounts[account].exponent;
  int? amount;
  String? sum;
  var from = 0;
  var to = 0;
  for (var i = 0; i < words.length && amount == null; i++) {
    if (_sumAt(all, used, i, exponent) case final s?) {
      (amount, from, to) = (s.minor, i, i + s.length);
      if (s.plain) sum = s.keys;
      // "Grab 25.000, itu 25.000 kali 4": the price is said twice.
      final price = _number(words, used, i)?.figure;
      for (var j = 0; j < words.length; j++) {
        final n = j >= from && j < to ? null : _number(words, used, j);
        if (n != null && n.figure == price && _large(n.figure)) {
          used.fillRange(j, j + n.length, true);
        }
      }
    }
  }
  if (amount == null) {
    for (var i = 0; i < words.length; i++) {
      final a = amountAt(words, used, i, exponent);
      if (a == null) continue;
      if (amount == null ||
          a.minor > amount ||
          a.minor == amount && a.length > to - from) {
        (amount, from, to) = (a.minor, i, i + a.length);
      }
      // Not from its middle: "satu koma lima juta" is no 5 juta.
      i += a.length - 1;
    }
  }
  // The number of times apart from the price: "25.000 lewat GoPay kali 4",
  // "split 300k by 3".
  final apart = <int>[];
  if (amount != null && sum == null) {
    final price = _number(words, used, from)?.figure;
    final splits = words.any((w) => w == 'split' || w == 'divided');
    for (var i = 0; i < words.length && price != null; i++) {
      if (used[i] || i >= from && i < to) continue;
      final sign = words[i] == 'by' && splits
          ? '÷'
          : _operators[words[i]] ?? _operators[all[i].raw];
      if (sign != '×' && sign != '÷') continue;
      // It has a figure of its own: "24/7".
      if (i > 0 && i != to && _number(words, used, i - 1) != null) continue;
      final at = words.elementAtOrNull(i + 1) == 'by' ? i + 2 : i + 1;
      if (at >= words.length || used[at] || at >= from && at < to) continue;
      final n = _number(words, used, at);
      final times = _people[words[at]]?.toString() ?? n?.figure;
      if (times == null || _large(times)) continue;
      final keys = '$price$sign$times';
      final value = calculate(keys, decimals: exponent);
      final minor = value == null ? null : _fits(value);
      if (minor == null) continue;
      amount = minor;
      if (exponent == 0 && !keys.contains('.')) sum = keys;
      apart.addAll([for (var j = i; j < at + (n?.length ?? 1); j++) j]);
      for (var j = 0; j < words.length; j++) {
        if (words[j] == 'split' || words[j] == 'divided') apart.add(j);
      }
      break;
    }
  }
  if (apart.isNotEmpty) claim(apart, const {});
  if (amount != null) {
    claim([for (var i = from; i < to; i++) i], _leadAmount);
    if (to < words.length && _currencies.contains(words[to])) used[to] = true;
  }

  final rest = [
    for (var i = 0; i < tokens.length; i++)
      if (!used[i]) i,
  ];
  while (rest.isNotEmpty && _talk.contains(words[rest.first])) {
    rest.removeAt(0);
  }
  while (rest.isNotEmpty && _talk.contains(words[rest.last])) {
    rest.removeLast();
  }
  final note = StringBuffer();
  for (final (n, i) in rest.indexed) {
    // What was one word stays one.
    if (n > 0 && tokens[rest[n - 1]].to != tokens[i].from) note.write(' ');
    note.write(tokens[i].raw);
  }
  final marks = <(int, int)>[];
  for (var i = 0; i < tokens.length; i++) {
    if (!claimed[i]) continue;
    // Neighbours are one mark.
    i > 0 && claimed[i - 1]
        ? marks.last = (marks.last.$1, tokens[i].to)
        : marks.add((tokens[i].from, tokens[i].to));
  }
  return QuickEntry(
    amountMinor: amount,
    sum: sum,
    account: account,
    budget: budget,
    category: category,
    daysAgo: day?.days,
    note: note.toString(),
    marks: marks,
  );
}
