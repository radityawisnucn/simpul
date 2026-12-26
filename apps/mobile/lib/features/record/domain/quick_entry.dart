import '../../setup/domain/money.dart';

/// Something a quick line can name: an account, Budget or category, by any of
/// [names]. [exponent] is the currency's, for accounts (IDR 0, USD 2).
class QuickCandidate {
  const QuickCandidate(this.names, {this.exponent = 0});

  final List<String> names;
  final int exponent;
}

/// What a quick line says (BR-47). A field the line did not settle is null;
/// [account], [budget] and [category] are indexes into the lists given.
class QuickEntry {
  const QuickEntry({
    this.amountMinor,
    this.account,
    this.budget,
    this.category,
    this.daysAgo,
    this.note = '',
  });

  final int? amountMinor;
  final int? account;
  final int? budget;
  final int? category;

  /// 0 for today, 1 for yesterday.
  final int? daysAgo;
  final String note;
}

final _edges = RegExp(r'^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$', unicode: true);
String normWord(String w) => w.toLowerCase().replaceAll(_edges, '');

List<String> _tokens(String s) => [
  for (final w in s.trim().split(RegExp(r'\s+')))
    if (normWord(w).isNotEmpty) normWord(w),
];

/// The candidate with the most of its names (whole words) in [words],
/// skipping [used] words, and marks those words used. Another candidate may
/// only match words the winner has too ("bca" inside "bca belanja"); any
/// other overlap, tie or second match is ambiguous: null, nothing marked.
int? _pick(
  List<String> words,
  List<bool> used,
  List<QuickCandidate> candidates,
) {
  final found = <int, Set<int>>{};
  for (var i = 0; i < candidates.length; i++) {
    for (final name in candidates[i].names) {
      final t = _tokens(name);
      for (var j = 0; j + t.length <= words.length && t.isNotEmpty; j++) {
        if ([
          for (var k = 0; k < t.length; k++)
            if (used[j + k] || words[j + k] != t[k]) k,
        ].isEmpty) {
          found.putIfAbsent(i, () => {}).addAll([
            for (var k = 0; k < t.length; k++) j + k,
          ]);
          break;
        }
      }
    }
  }
  if (found.isEmpty) return null;
  int chars(Set<int> at) => at.fold(0, (n, i) => n + words[i].length);
  final win = found.entries.reduce(
    (a, b) => chars(b.value) > chars(a.value) ? b : a,
  );
  final clear = found.entries.every(
    (e) =>
        e.key == win.key ||
        (win.value.containsAll(e.value) && chars(e.value) < chars(win.value)),
  );
  if (!clear) return null;
  for (final i in win.value) {
    used[i] = true;
  }
  return win.key;
}

final _amountToken = RegExp(
  r'^(?:rp\.?)?(\d+(?:[.,]\d+)*)(k|rb|ribu|jt|juta)?$',
);
final _grouped = RegExp(r'^\d{1,3}([.,]\d{3})+$');
final _decimal = RegExp(r'^(\d+)[.,](\d+)$');

/// Minor units of one word, null when it is not an amount. Integers only:
/// `25k` is 25.000, `1,5jt` 1.500.000; a figure that is not a whole number
/// of minor units (`25,5` in IDR) is not read.
int? _amount(String word, int exponent) {
  final m = _amountToken.firstMatch(word);
  if (m == null) return null;
  final number = m[1]!;
  final suffix = m[2];
  var digits = number;
  var scale = 0;
  if (suffix == null && _grouped.hasMatch(number)) {
    digits = number.replaceAll(RegExp(r'[.,]'), '');
  } else if (_decimal.firstMatch(number) case final d?) {
    digits = '${d[1]}${d[2]}';
    scale = d[2]!.length;
  } else if (!RegExp(r'^\d+$').hasMatch(number)) {
    return null;
  }
  final times = switch (suffix) {
    'k' || 'rb' || 'ribu' => 1000,
    'jt' || 'juta' => 1000000,
    _ => 1,
  };
  final scaled =
      BigInt.parse(digits) * BigInt.from(times) * BigInt.from(10).pow(exponent);
  final unit = BigInt.from(10).pow(scale);
  if (scaled % unit != BigInt.zero) return null;
  final minor = scaled ~/ unit;
  return minor == BigInt.zero || minor > BigInt.from(maxAmountMinor)
      ? null
      : minor.toInt();
}

/// Words that only make one amount together: "rp", a figure, a unit. Two
/// figures side by side stay two figures.
bool _spaced(List<String> words) =>
    !words.contains('') &&
    words.where((w) => w.startsWith(RegExp(r'\d'))).length == 1;

/// The largest amount that starts at word [i], and how many words it takes.
/// Speech puts a space inside an amount: "25 ribu", "Rp 25.000".
({int minor, int length})? amountAt(
  List<String> words,
  List<bool> used,
  int i,
  int exponent,
) {
  ({int minor, int length})? best;
  for (final n in [1, 2, 3]) {
    if (i + n > words.length || used.sublist(i, i + n).contains(true)) break;
    final a = _amount(words.sublist(i, i + n).join(), exponent);
    if (a == null || n > 1 && !_spaced(words.sublist(i, i + n))) continue;
    if (best == null || a >= best.minor) best = (minor: a, length: n);
  }
  return best;
}

const _days = [
  QuickCandidate(['hari ini', 'today']),
  QuickCandidate(['kemarin', 'yesterday']),
];

/// Reads one line (BR-47): "kopi 25k gopay kemarin". Words nothing claimed
/// become the note, in order. [fallbackExponent] is the exponent of the
/// account the form already has, for a line that names none.
QuickEntry parseQuickEntry(
  String line, {
  List<QuickCandidate> accounts = const [],
  List<QuickCandidate> budgets = const [],
  List<QuickCandidate> categories = const [],
  int fallbackExponent = 0,
  // False where the form cannot set a day, so the word is not lost.
  bool dates = true,
}) {
  final first = line.trim().split(RegExp(r'\r?\n')).first;
  final raw = [
    for (final w in first.split(RegExp(r'\s+')))
      if (w.isNotEmpty) w,
  ];
  final words = [for (final w in raw) normWord(w)];
  final used = List.filled(raw.length, false);

  final days = dates ? _pick(words, used, _days) : null;
  final account = _pick(words, used, accounts);
  final budget = _pick(words, used, budgets);
  final category = _pick(words, used, categories);

  final exponent = account == null
      ? fallbackExponent
      : accounts[account].exponent;
  int? amount;
  var from = 0;
  var to = 0;
  for (var i = 0; i < words.length; i++) {
    final a = amountAt(words, used, i, exponent);
    if (a == null) continue;
    if (amount == null ||
        a.minor > amount ||
        a.minor == amount && a.length > to - from) {
      (amount, from, to) = (a.minor, i, i + a.length);
    }
  }
  used.fillRange(from, to, true);

  return QuickEntry(
    amountMinor: amount,
    account: account,
    budget: budget,
    category: category,
    daysAgo: days,
    note: [
      for (var i = 0; i < raw.length; i++)
        if (!used[i]) raw[i],
    ].join(' '),
  );
}
