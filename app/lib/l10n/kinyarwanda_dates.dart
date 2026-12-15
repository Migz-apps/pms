import 'package:intl/date_symbol_data_custom.dart';
import 'package:intl/date_symbols.dart';
import 'package:intl/date_time_patterns.dart';

/// Locale code of Kinyarwanda.
const String kinyarwanda = 'rw';

// Day-month-year order, as used in Rwanda (same as British English).
const String _patternsFrom = 'en_GB';

var _registered = false;

/// Gives `intl` Kinyarwanda month and day names, which it does not ship.
/// Safe to call more than once.
void registerKinyarwandaDateFormats() {
  if (_registered) return;
  initializeDateFormattingCustom(
    locale: kinyarwanda,
    symbols: _kinyarwandaSymbols(),
    patterns: dateTimePatternMap()[_patternsFrom],
  );
  _registered = true;
}

/// Month names, January first; also read from leases by the lease reader.
const kinyarwandaMonths = [
  'Mutarama',
  'Gashyantare',
  'Werurwe',
  'Mata',
  'Gicurasi',
  'Kamena',
  'Nyakanga',
  'Kanama',
  'Nzeri',
  'Ukwakira',
  'Ugushyingo',
  'Ukuboza',
];
const _shortMonths = [
  'mut.',
  'gas.',
  'wer.',
  'mat.',
  'gic.',
  'kam.',
  'nya.',
  'kan.',
  'nze.',
  'ukw.',
  'ugu.',
  'uku.',
];
// Sunday first, as `intl` expects.
const _weekdays = [
  'Ku cyumweru',
  'Kuwa mbere',
  'Kuwa kabiri',
  'Kuwa gatatu',
  'Kuwa kane',
  'Kuwa gatanu',
  'Kuwa gatandatu',
];
const _shortWeekdays = ['cyu.', 'mbe.', 'kab.', 'gtu.', 'kan.', 'gnu.', 'gnd.'];
const _narrowWeekdays = ['C', 'M', 'K', 'G', 'K', 'G', 'G'];

List<String> _initials(List<String> names) => [
  for (final name in names) name[0].toUpperCase(),
];

DateSymbols _kinyarwandaSymbols() => DateSymbols(
  NAME: kinyarwanda,
  ERAS: const ['BCE', 'CE'],
  ERANAMES: const ['Mbere ya Yezu', 'Nyuma ya Yezu'],
  NARROWMONTHS: _initials(kinyarwandaMonths),
  STANDALONENARROWMONTHS: _initials(kinyarwandaMonths),
  MONTHS: kinyarwandaMonths,
  STANDALONEMONTHS: kinyarwandaMonths,
  SHORTMONTHS: _shortMonths,
  STANDALONESHORTMONTHS: _shortMonths,
  WEEKDAYS: _weekdays,
  STANDALONEWEEKDAYS: _weekdays,
  SHORTWEEKDAYS: _shortWeekdays,
  STANDALONESHORTWEEKDAYS: _shortWeekdays,
  NARROWWEEKDAYS: _narrowWeekdays,
  STANDALONENARROWWEEKDAYS: _narrowWeekdays,
  SHORTQUARTERS: const ['I1', 'I2', 'I3', 'I4'],
  QUARTERS: const [
    'igihembwe cya mbere',
    'igihembwe cya kabiri',
    'igihembwe cya gatatu',
    'igihembwe cya kane',
  ],
  AMPMS: const ['AM', 'PM'],
  DATEFORMATS: const ['EEEE, d MMMM y', 'd MMMM y', 'd MMM y', 'dd/MM/y'],
  TIMEFORMATS: const ['HH:mm:ss zzzz', 'HH:mm:ss z', 'HH:mm:ss', 'HH:mm'],
  DATETIMEFORMATS: const ['{1} {0}', '{1} {0}', '{1} {0}', '{1} {0}'],
  // Weeks start on Monday (0); Saturday and Sunday are the weekend.
  FIRSTDAYOFWEEK: 0,
  WEEKENDRANGE: const [5, 6],
  FIRSTWEEKCUTOFFDAY: 3,
);
