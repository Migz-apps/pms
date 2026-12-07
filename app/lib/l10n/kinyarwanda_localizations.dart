import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/kinyarwanda_dates.dart';

const _english = Locale('en');

/// Flutter's own widgets (buttons, menus, date picker) have no Kinyarwanda
/// texts. In Kinyarwanda they use their English texts, with Kinyarwanda month
/// and day names in calendars.
final List<LocalizationsDelegate<dynamic>> kinyarwandaFallbackDelegates = [
  const _KinyarwandaMaterialLocalizationsDelegate(),
  for (final delegate in GlobalMaterialLocalizations.delegates)
    if (delegate.type != MaterialLocalizations)
      _EnglishFallbackDelegate(delegate),
];

class _KinyarwandaMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const new();

  @override
  bool isSupported(Locale locale) => locale.languageCode == kinyarwanda;

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    registerKinyarwandaDateFormats();
    return SynchronousFuture(
      MaterialLocalizationEn(
        localeName: kinyarwanda,
        fullYearFormat: DateFormat.y(kinyarwanda),
        compactDateFormat: DateFormat('dd/MM/y', kinyarwanda),
        shortDateFormat: DateFormat.yMMMd(kinyarwanda),
        mediumDateFormat: DateFormat.MMMEd(kinyarwanda),
        longDateFormat: DateFormat.yMMMMEEEEd(kinyarwanda),
        yearMonthFormat: DateFormat.yMMMM(kinyarwanda),
        shortMonthDayFormat: DateFormat.MMMd(kinyarwanda),
        decimalFormat: NumberFormat.decimalPattern(_english.languageCode),
        twoDigitZeroPaddedFormat: NumberFormat('00', _english.languageCode),
      ),
    );
  }

  @override
  bool shouldReload(_KinyarwandaMaterialLocalizationsDelegate old) => false;
}

/// Serves another delegate's English texts when the app is in Kinyarwanda.
class _EnglishFallbackDelegate extends LocalizationsDelegate<dynamic> {
  const new(this._wrapped);

  final LocalizationsDelegate<dynamic> _wrapped;

  @override
  Type get type => _wrapped.type;

  @override
  bool isSupported(Locale locale) => locale.languageCode == kinyarwanda;

  @override
  Future<dynamic> load(Locale locale) => _wrapped.load(_english);

  @override
  bool shouldReload(_EnglishFallbackDelegate old) => false;
}
