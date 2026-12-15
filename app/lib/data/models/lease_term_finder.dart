import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/l10n/kinyarwanda_dates.dart';

/// What the lease text seems to say. Every value is only a suggestion: the
/// landlord confirms or corrects it, and anything unclear is left empty rather
/// than guessed.
class LeaseSuggestions {
  const new({
    this.rent,
    this.deposit,
    this.startDate,
    this.endDate,
    this.dueDay,
    this.noticeDays,
  });

  final Money? rent;
  final Money? deposit;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? dueDay;
  final int? noticeDays;

  bool get isEmpty => [
    rent,
    deposit,
    startDate,
    endDate,
    dueDay,
    noticeDays,
  ].every((value) => value == null);
}

const _englishMonths = [
  'january', 'february', 'march', 'april', 'may', 'june', //
  'july', 'august', 'september', 'october', 'november', 'december',
];
const _frenchMonths = [
  'janvier', 'février', 'mars', 'avril', 'mai', 'juin', //
  'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
];
const _daysPerMonth = 30;

// Keywords in English, French and Kinyarwanda, lower case.
const _rentWords = [
  'rent',
  'loyer',
  "amafaranga y'ubukode",
  'ubukode bwa buri',
];
const _depositWords = ['deposit', 'caution', 'garantie', 'ingwate'];
const _startWords = [
  'start', 'commenc', 'effective', 'begin', 'from', //
  'à compter', 'a compter', 'début', 'debut', 'guhera', 'gutangira', 'atangira',
];
const _endWords = [
  'end', 'expir', 'until', 'terminat', //
  "jusqu'", 'fin ', 'kugeza', 'kurangira', 'irangira',
];

final _amount = RegExp(
  r"(\d{1,3}(?:[ .,'  ]\d{3})+|\d{4,})(?:[.,](\d{2}))?(?!\d)",
);
final _currencyMark = RegExp(r'\b(rwf|frw|frs?|francs?|amafaranga)\b');
final _numericDate = RegExp(r'\b(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{4})\b');

/// Whether [line] has one of [words] at the start of a word: "end" is found
/// in "ends", never in "prend"; "rent" never in "current".
bool _names(String line, List<String> words) => words.any(
  (word) =>
      RegExp('(?<!\\p{L})${RegExp.escape(word)}', unicode: true).hasMatch(line),
);

/// Reads the key terms from the text of a lease in English, French or
/// Kinyarwanda. Amounts are in [currency] (the organisation's).
LeaseSuggestions findLeaseTerms(String text, {required String currency}) {
  final lines = text.toLowerCase().split('\n');
  final dates = _datesIn(lines);
  return LeaseSuggestions(
    rent: _amountNear(lines, _rentWords, currency, avoid: _depositWords),
    deposit: _amountNear(lines, _depositWords, currency),
    startDate: _dateNear(dates, _startWords) ?? _onlyTwo(dates)?.$1,
    // "from 01/01/2027 until 31/12/2027": the end is the line's last date.
    endDate: _dateNear(dates, _endWords, last: true) ?? _onlyTwo(dates)?.$2,
    dueDay: _dueDay(text.toLowerCase()),
    noticeDays: _noticeDays(text.toLowerCase()),
  );
}

/// The first amount on a line naming [words] (or on the line after it).
Money? _amountNear(
  List<String> lines,
  List<String> words,
  String currency, {
  List<String> avoid = const [],
}) {
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (!_names(line, words) || _names(line, avoid)) continue;
    for (final candidate in [line, if (i + 1 < lines.length) lines[i + 1]]) {
      final amount = _firstAmount(candidate, currency);
      if (amount != null) return amount;
    }
  }
  return null;
}

Money? _firstAmount(String line, String currency) {
  final marked = _currencyMark.hasMatch(line);
  for (final match in _amount.allMatches(line)) {
    final digits = match.group(1)!;
    final plain = int.tryParse(digits);
    // A bare 4-digit number is more likely a year than an amount.
    final looksLikeYear = plain != null && plain >= 1900 && plain <= 2100;
    if (looksLikeYear && !marked) continue;
    final money = Money.tryParse(
      match.group(2) == null ? digits : '$digits.${match.group(2)}',
      currency,
    );
    if (money != null && money.isPositive) return money;
  }
  return null;
}

/// A date found in the text: on which line, and where on it.
typedef _FoundDate = ({DateTime date, int line, int offset, String text});

List<_FoundDate> _datesIn(List<String> lines) {
  final months = [
    _englishMonths,
    _frenchMonths,
    [for (final month in kinyarwandaMonths) month.toLowerCase()],
  ];
  final found = <_FoundDate>[];
  for (final (number, line) in lines.indexed) {
    void add(Match match, String year, String month, String day) {
      final (y, m, d) = (int.parse(year), int.parse(month), int.parse(day));
      final date = DateTime(y, m, d);
      // 31/02/2027 is not a date: DateTime would roll it over.
      if (m >= 1 && m <= 12 && date.month == m && date.day == d) {
        found.add((date: date, line: number, offset: match.start, text: line));
      }
    }

    for (final match in _numericDate.allMatches(line)) {
      add(match, match.group(3)!, match.group(2)!, match.group(1)!);
    }
    for (final names in months) {
      for (final (index, name) in names.indexed) {
        final month = '${index + 1}';
        final dayFirst = RegExp(
          '\\b(\\d{1,2})(?:st|nd|rd|th|er)?\\s+$name\\s+(\\d{4})',
        );
        for (final match in dayFirst.allMatches(line)) {
          add(match, match.group(2)!, month, match.group(1)!);
        }
        final monthFirst = RegExp('\\b$name\\s+(\\d{1,2}),?\\s+(\\d{4})');
        for (final match in monthFirst.allMatches(line)) {
          add(match, match.group(2)!, month, match.group(1)!);
        }
      }
    }
  }
  return found
    ..sort((a, b) => a.line != b.line ? a.line - b.line : a.offset - b.offset);
}

/// The first (or [last]) date of the first line naming one of [words].
DateTime? _dateNear(
  List<_FoundDate> dates,
  List<String> words, {
  bool last = false,
}) {
  final first = dates.where((found) => _names(found.text, words));
  if (first.isEmpty) return null;
  final onLine = first.where((found) => found.line == first.first.line);
  return (last ? onLine.last : onLine.first).date;
}

/// Without keywords, two different dates are read as start and end.
(DateTime, DateTime)? _onlyTwo(List<_FoundDate> dates) {
  final distinct = {for (final found in dates) found.date}.toList()..sort();
  return distinct.length == 2 ? (distinct.first, distinct.last) : null;
}

final _dueDayPatterns = [
  RegExp(
    r'\b(\d{1,2})(?:st|nd|rd|th)?\s+(?:day\s+)?of\s+(?:each|every|the)\s+month',
  ),
  RegExp(r'on or before the\s+(\d{1,2})'),
  RegExp(r'\ble\s+(\d{1,2})(?:er)?\s+(?:de chaque|du)\s+mois'),
  RegExp(r'avant le\s+(\d{1,2})'),
  RegExp(r"tariki\s+ya\s+(\d{1,2})\s+(?:ya\s+|y'\s*)?buri\s+kwezi"),
  RegExp(r'bitarenze\s+tariki\s+ya\s+(\d{1,2})'),
];

int? _dueDay(String text) {
  for (final pattern in _dueDayPatterns) {
    final day = int.tryParse(pattern.firstMatch(text)?.group(1) ?? '');
    if (day != null && day >= 1 && day <= 31) {
      return day > lastDueDay ? lastDueDay : day;
    }
  }
  return null;
}

final _noticePatterns = [
  // "30 days' notice", "three (3) months notice"
  RegExp(
    r"\(?(\d{1,3})\)?\s*(days?|months?)['’]?\s+(?:written\s+|prior\s+)?notice",
  ),
  RegExp(r'notice (?:period )?of\s+\(?(\d{1,3})\)?\s*(days?|months?)'),
  RegExp(r'préavis\s+(?:de\s+)?\(?(\d{1,3})\)?\s*(jours?|mois)'),
  RegExp(r'\(?(\d{1,3})\)?\s*(jours?|mois)\s+de\s+préavis'),
  RegExp(r"integuza\s+(?:ry'|ya\s+|y')?\s*(iminsi|amezi)\s+\(?(\d{1,3})\)?"),
];

int? _noticeDays(String text) {
  for (final (index, pattern) in _noticePatterns.indexed) {
    final match = pattern.firstMatch(text);
    if (match == null) continue;
    // The Kinyarwanda form names the unit first: "iminsi 30".
    final (count, unit) = index == _noticePatterns.length - 1
        ? (match.group(2)!, match.group(1)!)
        : (match.group(1)!, match.group(2)!);
    final number = int.parse(count);
    final inMonths =
        unit.startsWith('month') || unit == 'mois' || unit == 'amezi';
    return inMonths ? number * _daysPerMonth : number;
  }
  return null;
}
